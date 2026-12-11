# Hosts

Three Hetzner Cloud servers in Falkenstein (`fsn1`), all NixOS on a single ZFS pool.

| Host | Type | Mesh IP | Role |
|------|------|---------|------|
| `freeman` | cx23 | `fd4b:3012:8da1:1::1` | PostgreSQL 18, Redis, ClickHouse, Prometheus, Alertmanager |
| `eli` | cx33 | `fd4b:3012:8da1:1::2` | Minecraft |
| `faithplate` | cx33 | `fd4b:3012:8da1:1::3` | HAProxy and every public service |

`freeman` is IPv6 only. The others are dual stack.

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

The hosts talk over a WireGuard mesh (`nix/features/mesh.nix`, interface `wg-mesh`) on Hetzner's private network (`enp7s0`). The private network only carries the mesh's UDP port.

On the mesh, the firewall only opens the ports in `modules.endpoints`, so a service another host connects to must declare one there. Every host resolves `<host>.mesh.internal` to a mesh address, for clients that can't take an IPv6 address (Immich).

Tailscale stays on the servers for admin access. It isn't trusted, so it opens nothing that isn't public.

## kleiner

`kleiner` is my machine at home, on the mesh at `fd4b:3012:8da1:1::10` (`kleiner.mesh.internal`). It runs the media services HAProxy forwards to (Jellyfin, Seer, Radarr, Sonarr) and Immich's machine learning, and is the second backup target.

It's behind NAT, so it dials each server's public IPv6 address, and the servers open the mesh's UDP port on `enp1s0` for it.

`kleiner` isn't NixOS. Its `/etc/wireguard/wg-mesh.conf` takes the PSKs from `sops -d --extract '["wireguard"]["psk"]["<host>-kleiner"]' secrets/<host>.yaml`:

```ini
[Interface]
Address = fd4b:3012:8da1:1::10/64
PrivateKey = <wg genkey; its wg pubkey goes in nix/keys/wireguard-kleiner.pub>

# Keys from nix/keys/wireguard-<host>.pub, endpoints from terraform/nixos-vars.json.
# Each peer's AllowedIPs must be its own address: WireGuard gives an address to one peer only
[Peer] # freeman
PublicKey = 54yX2vetpo1SzH/d8TR9i6ldsd5EY9oJXX6KTavX2Ec=
PresharedKey = <freeman-kleiner PSK>
Endpoint = [2a01:4f8:1c17:738a::1]:51820
AllowedIPs = fd4b:3012:8da1:1::1/128
PersistentKeepalive = 25

[Peer] # eli
PublicKey = wsBvBvGSxbsYv4/ZRP3KkkNYnJX5XBqWfbyemyE0sFM=
PresharedKey = <eli-kleiner PSK>
Endpoint = [2a01:4f8:c013:e721::1]:51820
AllowedIPs = fd4b:3012:8da1:1::2/128
PersistentKeepalive = 25

[Peer] # faithplate
PublicKey = +uXPXh2R+6aeTyYRgrTEjh1d8+exz5h10JjOgTinpD4=
PresharedKey = <faithplate-kleiner PSK>
Endpoint = [2a01:4f8:c013:3f17::1]:51820
AllowedIPs = fd4b:3012:8da1:1::3/128
PersistentKeepalive = 25
```

Then `systemctl enable --now wg-quick@wg-mesh`, and open SSH to the servers in firewalld. On the mesh, the media services and Immich's machine learning are only open to `faithplate`.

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
