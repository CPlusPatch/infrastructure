<!-- omit in toc -->
# Documentation

- [Machines](#machines)
- [Repository layout](#repository-layout)
- [Elements](#elements)
- [Deploying](#deploying)
- [Adding a service or domain](#adding-a-service-or-domain)
- [Secrets](#secrets)
- [Terraform](#terraform)
- [Monitoring and alerts](#monitoring-and-alerts)
- [Backups](#backups)
- [Restoring](#restoring)
- [Upgrading PostgreSQL](#upgrading-postgresql)
- [Minecraft](#minecraft)
- [Routine maintenance](#routine-maintenance)
- [Setting up a new host](#setting-up-a-new-host)

## Machines

Three Hetzner Cloud servers in Falkenstein (`fsn1`), all running NixOS on a single ZFS pool. Data that needs other settings than the defaults has its own dataset, declared in the host's `default.nix`: PostgreSQL's (`zroot/postgresql`, 32K records) on `freeman`, and Synapse's media (`zroot/synapse`, 1M records) on `faithplate`. Disko only creates datasets at install time, so on a running host create them by hand before deploying, or the mount fails.

| Host | Type | Mesh IP | Role |
|------|------|---------|------|
| `freeman` | cx23 | `fd4b:3012:8da1:1::1` | PostgreSQL 18, Redis, ClickHouse, Prometheus, Alertmanager |
| `eli` | cx33 | `fd4b:3012:8da1:1::2` | Minecraft |
| `faithplate` | cx33 | `fd4b:3012:8da1:1::3` | HAProxy and every public service |

`freeman` has no public IPv4 address, only IPv6. The others are dual stack.

The hosts talk to each other over a WireGuard mesh (`nix/features/mesh.nix`, interface `wg-mesh`), which runs over Hetzner's private network (`enp7s0`). The private network only carries the mesh's UDP port. On the mesh, the firewall only opens the ports in `modules.endpoints`, so a service another host connects to must declare one there. Every host also resolves `<host>.mesh.internal` to a mesh address, for clients that can't take an IPv6 address (Immich).

`kleiner`, my machine at home, is on the mesh too, at `fd4b:3012:8da1:1::10`. It runs the media services HAProxy forwards to (Jellyfin, Seer, Radarr, Sonarr) and is the second backup target. The servers reach it as `kleiner.mesh.internal`. It's behind NAT, so it dials each server's public IPv6 address, and the servers open the mesh's UDP port on `enp1s0` for it. Tailscale stays on the servers for admin access, but it isn't trusted, so it opens nothing that isn't public.

`kleiner` isn't NixOS. Its `/etc/wireguard/wg-mesh.conf`, with the PSKs from `sops -d --extract '["wireguard"]["psk"]["<host>-kleiner"]' secrets/<host>.yaml`:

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

Then `systemctl enable --now wg-quick@wg-mesh`, and open SSH and the media ports on `wg-mesh` in firewalld (only the servers can send on it):

```bash
firewall-cmd --permanent --new-zone=mesh
firewall-cmd --permanent --zone=mesh --add-interface=wg-mesh
firewall-cmd --permanent --zone=mesh --add-service=ssh
firewall-cmd --permanent --zone=mesh --add-port={8096,5055,7878,8989}/tcp
firewall-cmd --reload
```

> [!WARNING]
> The servers are on grandfathered prices. Never change `server_type` in `terraform/servers.tf`: resizing moves the server to current pricing for good.

## Repository layout

```
assets/                Modpacks (.mrpack) and server icons
html/                  Error pages and the bot challenge page, built into the cpluspatch-pages package
nix/    
  features/            Building blocks every host gets: VM hardware, networking, SSH, Tailscale, the shell, the monitoring agent
  hosts/    
    base/              Configuration shared by all hosts
    <host>/            Host-specific config: the services it runs, its host ID, etc
  modules/             Custom modules with options: backups, dns, haproxy, secrets
  packages/            The cpluspatch-pages package
  services/            One file per service, imported by the host that runs it
scripts/    
  new-host-key.sh      Generates a new host's age key before it's installed
  check-secrets.sh     Checks the sops files against the registry, run by nix flake check
secrets/               Sops files, one per group of hosts
  registry.nix         Which secrets each file holds, and which hosts can read it
terraform/             Hetzner servers and Cloudflare DNS
flake.nix              Inputs, the Colmena hive, checks, dev shell, formatter
```

## Elements

- **The hive** : `flake.nix` defines one Colmena node per host. Every node gets the modules in `defaults` (disko, sops-nix, the base config, ...) plus its own list. A host's `default.nix` mostly just lists the services it runs.

- **Host data from Terraform** : Terraform writes each server's addresses to `terraform/nixos-vars.json`. The flake reads that file and passes it to every module as the `infra` argument, so a service can say `infra.ips.freeman` instead of hardcoding its mesh address. The same data configures each host's static IPs in `nix/features/hetzner-network.nix`.

- **Other hosts' settings** : Colmena passes every host's configuration as `nodes`, so a service can read a value from the host that owns it instead of repeating it. A service that other hosts connect to declares its port in `modules.endpoints.<name>` (`nix/modules/endpoints.nix`), and consumers read its address from the host that runs it, like `nodes.eli.config.modules.endpoints.garage-s3.url`. Prometheus takes the list of vhosts to probe from `nodes.faithplate`.

- **HTTPS** : HAProxy on `faithplate` terminates TLS for everything and routes requests by host name. The setup is a module, `nix/modules/haproxy.nix`, and the site-wide rules (redirects, certificates, the services on `kleiner`) are in `nix/services/haproxy.nix`. Most services declare a vhost:

    ```nix
    modules.haproxy.vhosts.vaultwarden = {
        domain = "vault.cpluspatch.com";
        server = "127.0.0.1:8222";
    };
    ```

    That one block creates the routing rule, the backend, and the DNS record. Certificates come from two Let's Encrypt wildcards, `*.cpluspatch.com` (plus `*.lgs.cpluspatch.com`) and `cpluspatch.dev` (plus `*.cpluspatch.dev`), issued with DNS challenges through a Cloudflare API token. The build fails if a domain isn't covered by a certificate, so a vhost like `a.b.cpluspatch.com` would need its own cert first. The mail server keeps its own certificate for `faithplate.infra.cpluspatch.com`. The TLS settings are in [docs/security.md](docs/security.md#tls).

    A vhost with `protected = true` makes browsers solve a proof-of-work challenge before reaching it, like Anubis. It's for services that scrapers hammer, and doesn't affect API clients, which don't claim to be Mozilla. No vhost uses it at the moment.

- **Banlist** : `nix/services/banlist-data.nix` lists scrapers and scanners to keep out, with each address tagged by its origin AS, owner, country and network type, and `nix/services/banlist.nix` enforces it on `faithplate`. Its IPs and ranges are dropped by an nftables table (`inet banlist`, next to the regular firewall), for web traffic only (ports 80 and 443), so mail from cloud providers in the list still arrives. In HAProxy, nothing tells them they're blocked, so they have no reason to come back disguised: its paths (shell globs, matched from the start of the path) get an empty 404, as if there was nothing there, and its user agents (a case-insensitive regex), its headers and Google's crawlers coming from Google's addresses get their connection closed without an answer, unlogged. The banned crawlers asking for `robots.txt` get one that disallows everything, which the honest ones respect. Edit the list, run `scripts/tag-banlist.py` to tag new addresses (`--all` refreshes every tag, `--print FORMAT` outputs the list in another format, and ranges given as arguments or on stdin with `-` are tagged and printed instead), and deploy: the build checks both the nftables ruleset and HAProxy's config. `nft list table inet banlist` shows what's loaded. Each kind of ban goes to its own HAProxy backend (`banlist-paths`, `banlist-agents`, ...), and `banlist-metrics` exports the firewall's drop counters through node_exporter, so the HAProxy dashboard's "Bots and scrapers" section counts both.

- **DNS** : Services add their domains to `modules.dns.domains`. The flake collects them into its `domains` output, `terraform/domains.json` is a copy of that, and Terraform turns each entry into a CNAME to `<host>.infra.cpluspatch.com`. `nix flake check` fails when the JSON is out of date. Mail records (MX, SPF, DKIM, DMARC, autodiscovery) and the Minecraft SRV record are written by hand in `terraform/dns.tf`.

- **Databases** : Services declare the PostgreSQL role, Redis instance and ClickHouse user they use in `modules.databases` (`nix/modules/databases.nix`) and read the host and port back from it. `freeman` collects the declarations from every host: PostgreSQL creates a role and a database of the same name for each, Redis runs one instance per declaration with its backup job, ClickHouse accepts each user only from the host that declared it, and `postgresql-set-passwords` sets each role's password from its secret on every boot and deploy. A rebuilt `freeman` only needs its data restored, or nothing at all for a fresh start.

- **Build-time checks** : `nix flake check` builds every host, and the build itself validates the HAProxy config (warnings count as errors), the Prometheus config and alert rules, the Alertmanager config, the domains file, and the secrets (see [Secrets](#secrets)). If it passes, the config is at least well-formed.

## Deploying

Everything below runs inside the dev shell (`nix develop`, or automatically with direnv), which has Colmena, OpenTofu, sops, age, uv and the formatter.

```bash
nix flake check                          # build all hosts, run every check
colmena build                            # build without the checks
colmena apply --on freeman dry-activate  # show which units would restart, change nothing
colmena apply --on freeman               # build, copy and switch
colmena apply                            # all hosts at once
nix fmt                                  # format with alejandra
```

Some habits that have saved me trouble:

- Run `dry-activate` before anything touching networking, databases or HAProxy. It lists exactly which services will stop, start or reload.
- One thing it doesn't show: changing the database roles or setup on `freeman` (`postgresql.nix` or a `modules.databases` declaration, which only takes effect once `freeman` is deployed) restarts PostgreSQL itself, for about 10 seconds, because the setup units are part of `postgresql.target`. It also interrupts a running pgBackRest backup, so don't deploy such changes during one.
- Deploy one host at a time. When PostgreSQL or Redis on `freeman` restarts (or the host reboots), the services on `faithplate` log connection errors until they're back, then reconnect on their own.
- For changes that are only safe at boot (networking, kernel), use `colmena apply --on <host> boot` and then reboot, with the Hetzner console open just in case.
- When a deploy changes the Minecraft server's config, it stops the server and only starts its socket. Start it again with `systemctl start minecraft-server-wiki`.

To roll a host back to its previous generation:

```bash
ssh root@<host>.infra.cpluspatch.com nixos-rebuild switch --rollback
```

Older generations also show up in the GRUB menu, which you can reach from the Hetzner console.

**Updating inputs:**

```bash
nix flake update
nix flake check
colmena apply --on eli    # least important host first
```

nixpkgs tracks `nixos-unstable`. Read the NixOS evaluation warnings after an update.

nixpkgs dropped Sharkey on 2026-11-14, so its package comes from `nixpkgs-sharkey`, a second nixpkgs input pinned to the last revision that had it. `nix flake update` doesn't move it. The module is kept in `nix/modules/sharkey.nix` as `modules.sharkey`. To update Sharkey, package it in this repo.

## Adding a service or domain

1. Write `nix/services/<name>.nix`. For anything behind HTTPS, add a `modules.haproxy.vhosts.<name>` block like the one above, and a `services.backups.jobs.<name>.source` line if it keeps state. For a database, declare `modules.databases.postgresql.<role>` or `modules.databases.redis.<name>` with `password` set to its sops secret (`config.sops.secrets."postgresql/<role>"`) and, for Redis, a `port` no other instance uses. Add the secret to `faithplate-freeman` in `secrets/registry.nix`.
2. Import it in `nix/hosts/<host>/default.nix`.
3. Regenerate the DNS file and check everything:

   ```bash
   nix eval --json .#domains | jq -S . > terraform/domains.json
   nix flake check
   ```

4. Create the DNS record, then deploy:

   ```bash
   cd terraform && tofu apply
   colmena apply --on faithplate
   ```

Domains that HAProxy serves through hand-written rules (`modules.haproxy.acls`) instead of a vhost, like Synapse's, go in `modules.haproxy.httpsDomains`, so the certificate check still covers them. HAProxy evaluates `http-request` rules before `use_backend` ones whatever their order, so the module groups the lines by directive and drops comments. Domains that aren't HTTPS at all, like the Minecraft server, go straight into `modules.dns.domains`.

## Secrets

Secrets are [sops](https://github.com/getsops/sops) files in `secrets/`, encrypted with post-quantum age keys (`age1pq`). Each host decrypts with its own key in `/var/lib/sops-nix/key.txt`, and only receives the files it needs:

| File | Readable by |
|------|-------------|
| `common.yaml` | all hosts (backup credentials) |
| `faithplate-freeman.yaml` | `faithplate`, `freeman` (database passwords both sides need) |
| `faithplate.yaml` | `faithplate` |
| `freeman.yaml` | `freeman` |
| `eli.yaml` | `eli` |

My personal age key (`~/.config/sops/age/keys.txt`) can read all of them. Recipients are set in `.sops.yaml`. Make a new key with `age-keygen -pq`.

```bash
sops secrets/faithplate.yaml                    # open in $EDITOR
sops decrypt --extract '["ntfy"]["topic"]' secrets/freeman.yaml

# Add a value without it ending up in shell history
read -rs V && printf '%s' "$V" | jq -Rs . \
  | sops set --value-stdin secrets/faithplate.yaml '["service"]["password"]'; unset V
```

A new secret also needs declaring in `secrets/registry.nix`, under the file it lives in. `nix flake check` compares the registry with the files, which works without decrypting anything since sops leaves key names in plaintext:

- every registered secret exists in its file, and the file holds nothing else
- `.sops.yaml` encrypts each file for exactly the hosts the registry lists (plus admins)
- each file is actually encrypted for those recipients, i.e. `sops updatekeys` was run

After changing recipients in `.sops.yaml`, re-encrypt the affected files with `sops updatekeys secrets/<file>.yaml`. When removing a recipient, also run `sops rotate -i secrets/<file>.yaml`: `updatekeys` keeps the file's data key, which the removed key can still read from the old ciphertext.

## Terraform

The state is local: `terraform/terraform.tfstate`, alongside `terraform.tfvars` with the Hetzner and Cloudflare tokens. Both are gitignored and should stay `chmod 600`.

```bash
cd terraform
tofu plan
tofu apply
```

The servers have delete and rebuild protection on. Removing a server means turning protection off in `servers.tf` and applying that first.

## Monitoring and alerts

`freeman` runs Prometheus, Alertmanager and the blackbox exporter. Every host runs `node_exporter` on its private address.

- **Dashboard:** [stats.cpluspatch.com](https://stats.cpluspatch.com), "Infrastructure" folder: Infrastructure, HAProxy, PostgreSQL, S3 (Garage) and Bot hunting (from the request log below). They're provisioned from `nix/services/grafana-dashboards/` and read-only in the UI, so change the JSON in the repo instead. Dashboards made in the UI live in "General" and aren't touched by deploys.
- **Prometheus:** port 9090 on `freeman`, reachable over the mesh, including from `kleiner`.
- **Probes:** every HTTPS vhost, `matrix.cpluspatch.dev`, the Minecraft port, SMTP (STARTTLS on 25, over the mesh) and submission and IMAP over TLS (465, 993) are probed from `freeman` every 20 seconds. The HTTPS list comes from HAProxy's vhosts, so new services are picked up automatically.
- **Scraped:** node exporters, HAProxy, Garage, PostgreSQL, ClickHouse, every Redis server (through one `redis_exporter`), and Synapse. A service on another host is scraped when its `modules.endpoints` entry sets `metrics`. The PostgreSQL exporter includes the 50 most expensive queries, from `pg_stat_statements`.
- **HAProxy's log** (`journalctl -u haproxy` on `faithplate`) only has errors: 5xx responses, failed connections, and responses that took over 2 seconds to start. Logging every request would mostly be noise, so those go to ClickHouse instead.
- **Request log:** every request HAProxy logs is stored in the `haproxy.requests` table of ClickHouse on `freeman` for 30 days, with the client's AS number, AS name and country, to find bots to ban. The banlist's silent drops aren't. Vector on `faithplate` receives the requests from HAProxy and inserts them (`nix/services/request-log.nix`). The network comes from the iptoasn.com list, which `freeman` reloads every week (`nix/services/request-log-db.nix`). Query strings are stripped from the stored paths, as they can hold tokens.

Alert rules are in `nix/services/prometheus.nix`:

| Alert | Fires when |
|-------|------------|
| `HostDown` | A node exporter can't be scraped for 3 minutes |
| `EndpointDown` | A probe has failed for 5 minutes |
| `DiskSpaceLow` / `DiskSpaceCritical` | Under 15% / 5% free |
| `DiskFillsWithin24h` | The last 6 hours' trend reaches zero within a day |
| `MemoryPressure` | Processes spend over 10% of their time waiting for memory, for 15 minutes |
| `MemoryAlmostExhausted` | Under 2% available, counting ZFS' reclaimable cache as available |
| `HighCpu` | Over 90% for 30 minutes |
| `ZfsPoolUnhealthy` | A pool isn't `ONLINE` |
| `UnitFailed` | A systemd unit is in the failed state |
| `BackupStale` | A daily backup timer hasn't run for 36 hours, or a weekly one for 8 days |
| `PostgresDown` | The Postgres exporter can't reach the database |
| `WalArchivingStalled` | PostgreSQL hasn't archived WAL for 30 minutes, usually because a pgBackRest repository is unreachable |
| `RedisDown` | A Redis server can't be reached by the exporter |
| `CertificateExpiringSoon` | A probed certificate expires in under 14 days (renewal normally happens at 30) |
| `ScrapeTargetDown` | Any other metrics endpoint is down for 10 minutes |

**Public status feed.** The status board on cpluspatch.com reads [static.cpluspatch.com/status.json](https://static.cpluspatch.com/status.json), which `status-feed` (`nix/services/status-feed.nix`) rewrites every 20 seconds on `faithplate`. It holds whether each host's node exporter is up, the number of firing alerts (not their names or descriptions), and for each public service its last 30 results (10 minutes) plus its latest response time for probed ones. The services are an allowlist of public names in that file, and the queries are fixed at build time: each series is renamed to its public name and aggregated by it, so no other label reaches the feed. Prometheus and Grafana stay private, as Prometheus' API would run any query, including expensive ones, and its labels hold private addresses, Redis URLs, unit names and mountpoints. When a query fails, the previous file stays in place and `generatedAt` stops moving.

Alerts go to a private [ntfy](https://ntfy.sh) topic on ntfy.sh. Get its name with `sops decrypt --extract '["ntfy"]["topic"]' secrets/freeman.yaml` and subscribe to it in the app. Critical alerts arrive at urgent priority, warnings at default, and resolved messages at low.

Alertmanager has no web UI exposed and `amtool` isn't installed, so use its API on `freeman`:

```bash
# What's firing
curl -s localhost:9093/api/v2/alerts | jq '.[].labels'

# Silence an alert for two hours, e.g. during maintenance
curl -s -X POST localhost:9093/api/v2/silences -H 'Content-Type: application/json' -d "{
  \"matchers\": [{\"name\": \"alertname\", \"value\": \"HostDown\", \"isRegex\": false}],
  \"startsAt\": \"$(date -u +%FT%TZ)\", \"endsAt\": \"$(date -u -d '+2 hours' +%FT%TZ)\",
  \"createdBy\": \"jesse\", \"comment\": \"maintenance\"}"

# Send a test notification that resolves itself after two minutes
curl -s -X POST localhost:9093/api/v2/alerts -H 'Content-Type: application/json' -d "[{
  \"labels\": {\"alertname\": \"TestNotification\", \"severity\": \"warning\"},
  \"annotations\": {\"summary\": \"Test alert\"},
  \"endsAt\": \"$(date -u -d '+2 min' +%FT%TZ)\"}]"
```

## Backups

Every backup goes to two places: S3 at Fastly (`eu-central.object.fastlystorage.app`, bucket `backups`), and SFTP to `kleiner:/mnt/HDD1/Backups/Infra`.

**Files (restic).** A service adds `services.backups.jobs.<name>.source = "/var/lib/<name>";`, and `nix/modules/backups.nix` turns that into a restic job, `s3-<name>`, that runs daily at a random time between midnight and 3am (between 01:00 and 02:30 on `freeman`, around pgBackRest's backups). Before each run the job snapshots the ZFS dataset holding the source and backs up the snapshot, so databases and other files that change mid-run are captured consistently. After a successful run, `restic-copy-<name>` copies the new snapshots to `kleiner`. The source is only read once, and when `kleiner` is off, the next copy catches up on every snapshot it missed.

Every Sunday from 05:00, `restic-maintenance-<name>` prunes both repositories down to 7 daily, 5 weekly and 12 monthly snapshots, and checks them by reading back a random 10% of the data.

One job is special: `immich-media` backs up the photos on the Hetzner storage box (`/mnt/fs-01b/immich`), which is CIFS, so it skips the ZFS snapshot (`zfsSnapshot = false`). Immich's database is on `freeman` with the others, so pgBackRest covers it.

> [!WARNING]
> One trap: services with `DynamicUser` keep their data in `/var/lib/private/<name>`, and `/var/lib/<name>` is only a symlink. restic stores a symlink as a symlink, so the source must be the real directory. This went unnoticed for months on three services.

**PostgreSQL on `freeman` (pgBackRest).** WAL is archived continuously to both repositories, so a restore can go to any point in time. Full backups run on Sundays and incremental ones the other days: repo 1 (Fastly S3, `/pgbackrest`) at midnight, repo 2 (`kleiner`) at 03:00. Each repository keeps 4 full backups, so about a month of history. Both are encrypted with AES-256, each with its own passphrase from sops (`pgbackrest/repo1_cipher_pass`, `repo2_cipher_pass` in `secrets/freeman.yaml`), so a restore on a new host needs the admin age key.

Archiving is asynchronous, so each repository receives WAL independently: when `kleiner` is off, Fastly stays current and PostgreSQL keeps the WAL `kleiner` hasn't received yet. Past 8 GiB (`archive-push-queue-max`) that WAL is dropped to protect the disk, and `kleiner` can't restore past that point until its next full backup. `WalArchivingStalled` fires after 30 minutes without archiving, and the backup jobs to Fastly still run while `kleiner` is unreachable.

**Not backed up:**
- Nextcloud's files, Versia's media and Sharkey's media. They live only in Fastly buckets.
- Nextcloud's `/var/lib/nextcloud`, which holds `config.php` and its instance secrets.
- Prometheus' data. Compaction rewrites it every day, so each backup would add hundreds of megabytes of metrics that are only useful while recent.

**Checking on them:**

```bash
systemctl list-timers 'restic-*' 'pgbackrest-*'
journalctl -u restic-backups-s3-synapse -u restic-copy-synapse -n 30
restic-s3-synapse snapshots
```

The Grafana dashboard's backup table shows how long ago each job last ran, and `BackupStale` fires after 36 hours (8 days for the weekly full PostgreSQL backups).

## Restoring

Stop the service before restoring over its data, and restore into a temporary directory first when you can.

**From restic.** Every job has a wrapper for each repository (`restic-s3-<name>`, `restic-sftp-<name>` for `kleiner`) with the credentials already loaded. Snapshots taken from ZFS keep the snapshot path, `<dataset mount point>/.zfs/snapshot/restic-s3-<name>/<rest of the source>`, so point the restore at that subfolder. It's the same on `kleiner`, whose snapshots are copies:

```bash
restic-s3-vaultwarden snapshots

# Restore the latest snapshot's contents into /tmp/restore
restic-s3-vaultwarden restore 'latest:/.zfs/snapshot/restic-s3-vaultwarden/var/lib/vaultwarden' --target /tmp/restore

# Add --dry-run to see what would be restored without writing anything
# Use a snapshot ID instead of "latest" for an older one
# From kleiner instead: restic-sftp-vaultwarden, same path. Its snapshots from before October
# 2026 were made directly, with restic-sftp-vaultwarden in the path instead
```

Then stop the service, move its directory aside, copy the restored one into place with the right owner, and start it again.

`immich-media` has no snapshot prefix: `restic-s3-immich-media restore latest --target /tmp/restore` gives `/tmp/restore/mnt/fs-01b/immich`.

**PostgreSQL on `freeman`.** pgBackRest needs the S3 credentials and the repositories' passphrases from the environment file. Without them, even `info` fails. Open a shell as `postgres` with them loaded:

```bash
sudo -u postgres bash
set -a; . /run/secrets/rendered/pgbackrest-s3-env; set +a

pgbackrest --stanza=main info    # backups in both repos
```

Then, with PostgreSQL stopped (`systemctl stop postgresql`, from a root shell):

```bash
# Latest backup plus all archived WAL. Uses repo 1, falling back to repo 2
pgbackrest --stanza=main restore --delta

# Restore from kleiner instead
pgbackrest --stanza=main restore --delta --repo=2

# Point in time
pgbackrest --stanza=main restore --delta --type=time \
  --target='2026-10-05 14:30:00+02' --target-action=promote
```

and `systemctl start postgresql` afterwards.

`--delta` reuses files that haven't changed instead of needing an empty data directory. Restoring rolls back every database on `freeman` at once. To recover a single database, restore to a scratch data directory with `--pg1-path`, start a temporary instance on another port, and `pg_dump` what you need from it.

## Upgrading PostgreSQL

Major versions of PostgreSQL on `freeman` change the on-disk format, so they go through `pg_upgrade`, wrapped in `upgrade-postgresql` (`nix/services/postgresql.nix`). Every service on `faithplate` that uses the database is down meanwhile, usually 10 to 20 minutes.

> [!WARNING]
> Never deploy the new `services.postgresql.package` before running the script: PostgreSQL would start on an empty data directory, and the services would create fresh databases in it.

1. Set `upgradeTo` to the next version and deploy. This only installs the script and the new binaries.
2. Check the clusters are compatible, without stopping anything: `upgrade-postgresql --check`
3. Take a full backup to both repositories (`systemctl start pgbackrest-main-full`, then `pgbackrest-main-full-kleiner`).
4. Stop the services on `faithplate` that use the database, then on `freeman`:

   ```bash
   systemctl stop postgresql
   zfs snapshot zroot/postgresql@pre-pg-upgrade   # the old data directory, for rolling back
   upgrade-postgresql                         # pg_upgrade --link into /var/lib/postgresql/<new>
   ```

5. Set `services.postgresql.package` to the new version and deploy `freeman`. PostgreSQL starts on the upgraded directory.
6. Follow what `pg_upgrade` printed at the end: `vacuumdb --all --analyze-in-stages --missing-stats-only`, and `update_extensions.sql` if it wrote one. The script moves that file and `delete_old_cluster.sh` to `/var/lib/postgresql/upgrade-<new>`, as pgbackrest fails on files it can't read in the data directory. Then move the backups to the new version, with the S3 credentials loaded as in [Restoring](#restoring):

   ```bash
   pgbackrest --stanza=main stanza-upgrade
   systemctl start pgbackrest-main-full pgbackrest-main-full-kleiner
   ```

7. Start the services on `faithplate` again.

To roll back before step 6, stop PostgreSQL, clone the snapshot (`zfs clone zroot/postgresql@pre-pg-upgrade zroot/pg-rollback`), copy the old data directory back from it, and deploy the previous package. Once everything works and a full backup of the new version exists, run `delete_old_cluster.sh` as `postgres` (with `--link` it only removes the old directory's names for the files) and destroy the snapshot.

## Minecraft

`eli` runs one server, `wiki`, with the Yuri-Aero modpack. Players connect to `mc.cpluspatch.com`, which is HAProxy on `faithplate` forwarding to `eli` over the mesh, so `eli` doesn't expose the game port publicly. The other modpacks in `assets/` are from older servers.

```bash
journalctl -u minecraft-server-<name> -f                   # console output
echo 'neoforge tps' > /run/minecraft/<name>.stdin          # run a console command
systemctl restart minecraft-server-<name>
```

The RCON password is `minecraft/rcon_password` in `secrets/eli.yaml`, on port 10003.

Each server has its own file in `nix/services/minecraft-servers/`, imported by `default.nix` there, which holds the shared setup (EULA, RCON secret, management socket, backups). The `wiki` server's JVM settings and `server.properties` are in `wiki.nix`: a 5 GiB heap with G1 and Aikar's flags. Don't go above 5 GiB, since the host only has 8 GiB and ZFS' cache is capped at 1 GiB to leave room for it.

Updating the modpack means replacing the `.mrpack` in `assets/` and updating `packHash` in the server's file. The build prints the right hash if it's wrong. Mods that crash on startup can go in `excludedMods`.

## Routine maintenance

- **Health** :

    ```bash
    systemctl --failed
    zpool status                 # scrubs run automatically
    journalctl -p err -b         # errors since boot
    ```

- **Disk and logs** : The Nix store is garbage-collected weekly, removing generations older than 14 days. Journald keeps at most 500 MB or one month per host, and always leaves 2 GB free. Prometheus keeps 90 days or 5 GB, whichever comes first. Synapse drops media cached from other servers after 90 days, and `synapse-auto-compressor` on `freeman` compresses its state tables every night at 04:00.

- **Certificates** : they renew on their own and reload HAProxy, Postfix and Dovecot as needed. To force a renewal:

    ```bash
    systemctl start acme-order-renew-wildcard-cpluspatch-com
    journalctl -u acme-order-renew-wildcard-cpluspatch-com -f
    ```

    The challenge uses Cloudflare's resolver (1.1.1.1) for its propagation check, because the local resolver caches the missing TXT record and the check never succeeds.

- **Rebooting** : Check that no backup is running first (`systemctl list-units --state=activating,active 'restic-*.service' 'pgbackrest-*.service'` should list nothing), especially around 03:00, when the pgBackRest backup to `kleiner` can take a while. Reboot `freeman` last if you're doing all three, since everything else depends on it. Services on `faithplate` reconnect by themselves once it's back. Versia waits for the databases before starting.

## Setting up a new host

> [!NOTE]
> This hasn't been done end to end since the move to per-host secrets. Expect to adjust it.

1. Add an entry to `local.servers` in `terraform/servers.tf`, then `tofu apply`. This creates the server with Ubuntu and adds its addresses to `nixos-vars.json`.
2. Generate its age key: `./scripts/new-host-key.sh`. It prints the public key and a directory.
3. Add the age key to `.sops.yaml`, plus a creation rule for `secrets/<host>.yaml` if it needs its own secrets. Then run `sops updatekeys secrets/common.yaml` (and any other file it should read).
4. Create `nix/hosts/<host>/default.nix` with a new `networking.hostId` (`head -c4 /dev/urandom | od -A none -t x4`). The disk defaults to `/dev/sda` and the hardware config is shared, as every Hetzner VM is the same. Add `<host>.imports` to the hive in `flake.nix`, and the host to `hosts` in `secrets/registry.nix` for the files it reads.
5. Add the host to the WireGuard mesh: a free address in `infra.mesh` in `flake.nix`, a key from `wg genkey` as `wireguard/private_key` in `secrets/<host>.yaml`, its public key (`wg pubkey`) in `nix/keys/wireguard-<host>.pub`, and a `wg genpsk` key for each other host as `wireguard/psk/<a>-<b>` (names sorted) in a file only those two hosts read.
6. Install NixOS over the Ubuntu image:

   ```bash
   nix build .#colmenaHive.nodes.<host>.config.system.build.diskoScript -o disko
   nix build .#colmenaHive.toplevel.<host> -o system
   nix run github:nix-community/nixos-anywhere -- \
     --store-paths ./disko ./system \
     --extra-files <directory from step 2> root@<public ip>
   ```

7. Delete the key directory from step 2. From then on, deploy with `colmena apply --on <host>`.
