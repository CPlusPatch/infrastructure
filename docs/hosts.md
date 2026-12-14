# Hosts

Three Hetzner Cloud servers in Falkenstein (`fsn1`), all NixOS on a single ZFS pool.

| Host | Type | Mesh IP | Role |
|------|------|---------|------|
| `freeman` | cx23 | `fd4b:3012:8da1:1::1` | PostgreSQL 18, Redis, ClickHouse, Prometheus, Alertmanager, Atuin, screenshots (public through `faithplate`) |
| `eli` | cx33 | `fd4b:3012:8da1:1::2` | Minecraft |
| `faithplate` | cx33 | `fd4b:3012:8da1:1::3` | HAProxy and every public service |

`faithplate` has the only public IPv4 address. The others are IPv6 only.

> [!WARNING]
> The servers are on grandfathered prices. Never change `server_type` in `terraform/servers.tf`: resizing moves the server to current pricing for good.

## ZFS datasets

Data that needs non-default settings has its own dataset, declared in the host's `default.nix`:

| Host | Dataset | Record size |
|------|---------|-------------|
| `freeman` | `zroot/postgresql` | 32K |
| `faithplate` | `zroot/synapse` | 1M |

Disko only creates datasets at install time. On a running host, create a new one by hand before deploying, or the mount fails.

## Mesh

The hosts talk over a WireGuard mesh (`nix/features/mesh.nix`, interface `wg-mesh`) between their public IPv6 addresses.

On the mesh, the firewall only opens the ports in `modules.endpoints`, and only to the servers. Other peers (`kleiner`, `caroline`) get a port when the endpoint lists them in `clients`. Every server resolves `<host>.mesh.internal` to a mesh address, for clients that can't take an IPv6 address (Immich). `kleiner` and `caroline` get the names from lines added by hand to their `/etc/hosts`, copied from a server's:

```bash
ssh freeman.infra.cpluspatch.com grep mesh.internal /etc/hosts
```

Tailscale stays on the servers for admin access. It isn't trusted, so it opens nothing that isn't public.

## kleiner

`kleiner` is my machine at home, on the mesh at `fd4b:3012:8da1:1::10` (`kleiner.mesh.internal`). It runs the media services HAProxy forwards to (Jellyfin, Seer, Radarr, Sonarr) and Immich's machine learning, and is the second backup target.

It's behind NAT, so it dials the servers and they have no endpoint for it.

`kleiner` isn't NixOS and uses wg-quick. `mesh-config` prints its config, run from the repo root since it decrypts the PSKs with my age key. It reads the private key from stdin, here from the current config:

```bash
new=$(mktemp)
sudo sed -n 's/^PrivateKey = //p' /etc/wireguard/wg-mesh.conf | nix run .#mesh-config -- kleiner > "$new" \
  && sudo install -m 600 "$new" /etc/wireguard/wg-mesh.conf
rm "$new"
sudo systemctl enable --now wg-quick@wg-mesh
```

NetworkManager must not manage the interface. It can take it down and drop its address while the tunnel still handshakes, which `MeshPeerDown` reports:

```bash
nmcli device set wg-mesh managed no
```

Open SSH to the servers in firewalld. On the mesh, the media services and Immich's machine learning are only open to `faithplate`.

```bash
firewall-cmd --permanent --new-zone=mesh
firewall-cmd --permanent --zone=mesh --add-interface=wg-mesh
firewall-cmd --permanent --zone=mesh --add-service=ssh

firewall-cmd --permanent --new-service=media
firewall-cmd --permanent --service=media --add-port={8096,5055,7878,8989}/tcp
firewall-cmd --permanent --new-service=immich-ml
firewall-cmd --permanent --service=immich-ml --add-port=8262/tcp

for service in media immich-ml; do
  firewall-cmd --permanent --zone=mesh --add-rich-rule="rule family=ipv6 source address=fd4b:3012:8da1:1::3 service name=$service accept"
done

firewall-cmd --reload
```

## caroline

`caroline` is my laptop on EndeavourOS, on the mesh at `fd4b:3012:8da1:1::11`. Like `kleiner`, it is behind NAT and dials the servers. It reaches Prometheus, PostgreSQL and Atuin only.

NetworkManager manages its tunnel, since the laptop roams. Its private key is in `~/.config/wg-mesh/private.key`. The mesh only works on networks with IPv6, because `freeman` and `eli` have no public IPv4.

From the repo on an admin machine, generate the config on `caroline`:

```bash
dir=$(ssh caroline mktemp -d)
ssh caroline cat .config/wg-mesh/private.key \
  | nix run .#mesh-config -- caroline | ssh caroline "cat > $dir/wg-mesh.conf"
```

Then on `caroline`, import it into a firewalld zone that drops everything, since the laptop serves nothing over the mesh:

```bash
nmcli connection import type wireguard file "$dir/wg-mesh.conf"
nmcli connection modify wg-mesh connection.zone drop
rm -r "$dir"
```

## Adding a mesh peer

For a peer that isn't a NixOS server:

1. Add its address to `mesh` in `flake.nix`.
2. Put its public key (`wg pubkey`) in `nix/keys/wireguard-<name>.pub`.
3. For each server, add a `wg genpsk` key to its sops file and to `secrets/registry.nix`, named `wireguard/psk/<a>-<b>` with the two host names sorted.
4. Deploy the servers with `colmena apply`.
5. Generate its config with `mesh-config` as above.

## Adding a host

> [!NOTE]
> This hasn't been done end to end since the move to per-host secrets. Expect to adjust it.

1. Add an entry to `local.servers` in `terraform/servers.tf`, then `tofu apply`. This creates the server with Ubuntu and adds its addresses to `nixos-vars.json`.
2. Generate its age key with `./scripts/new-host-key.sh`. It prints the public key and a directory.
3. Add the age key to `.sops.yaml`, plus a creation rule for `secrets/<host>.yaml` if it needs its own secrets. Then run `sops updatekeys` on every file it should read.
4. Create `nix/hosts/<host>/default.nix` with a new `networking.hostId` (`head -c4 /dev/urandom | od -A none -t x4`). The disk defaults to `/dev/sda` and the hardware config is shared, as every Hetzner VM is the same. Add `<host>.imports` to the hive in `flake.nix`, and the host to `hosts` in `secrets/registry.nix` for the files it reads.
5. Add the host to the mesh:
   - a free address in `infra.mesh` in `flake.nix`
   - a key from `wg genkey` as `wireguard/private_key` in `secrets/<host>.yaml`
   - its public key (`wg pubkey`) in `nix/keys/wireguard-<host>.pub`
   - a `wg genpsk` key for each other host as `wireguard/psk/<a>-<b>` (names sorted), in a file only those two hosts read
6. Install NixOS over the Ubuntu image:

   ```bash
   nix build .#colmenaHive.nodes.<host>.config.system.build.diskoScript -o disko
   nix build .#colmenaHive.toplevel.<host> -o system
   nix run github:nix-community/nixos-anywhere -- \
     --store-paths ./disko ./system \
     --extra-files <directory from step 2> root@<public ip>
   ```

7. Delete the key directory from step 2. From then on, deploy with `colmena apply --on <host>`.
