# Deploying

Everything here runs in the dev shell (`nix develop`, or direnv), which has Colmena, OpenTofu, sops, age, uv and the formatter.

```bash
nix flake check                          # build all hosts, run every check
colmena build                            # build without the checks
colmena apply --on freeman dry-activate  # show which units would restart, change nothing
colmena apply --on freeman               # build, copy and switch
colmena apply                            # all hosts at once
nix fmt <files>                          # format with alejandra
```

## Habits

- Run `dry-activate` before anything touching networking, databases or HAProxy. It lists which services will stop, start or reload.
- `dry-activate` doesn't show one thing: changing `postgresql.nix` or a `modules.databases` declaration restarts PostgreSQL on `freeman` for about 10 seconds, because the setup units are part of `postgresql.target`. It also interrupts a running pgBackRest backup, so don't deploy such changes during one. A `modules.databases` change only takes effect once `freeman` is deployed.
- Deploy one host at a time. When PostgreSQL or Redis on `freeman` restarts, the services on `faithplate` log connection errors until it's back, then reconnect.
- For changes that are only safe at boot (networking, kernel), use `colmena apply --on <host> boot` and reboot, with the Hetzner console open.
- A deploy that changes the Minecraft server's config stops the server and only starts its socket. Start it with `systemctl start minecraft-server-wiki`.

## Rolling back

```bash
ssh root@<host>.infra.cpluspatch.com nixos-rebuild switch --rollback
```

Older generations are also in the GRUB menu, from the Hetzner console.

## Updating inputs

```bash
nix flake update
nix flake check
colmena apply --on eli    # least important host first
```

nixpkgs tracks `nixos-unstable`. Read the NixOS evaluation warnings after an update.

nixpkgs dropped Sharkey on 2026-11-14. Its package comes from `nixpkgs-sharkey`, a second nixpkgs input pinned to the last revision that had it, which `nix flake update` doesn't move. The module is kept in `nix/modules/sharkey.nix` as `modules.sharkey`. To update Sharkey, package it in this repo.

## Adding a service or domain

1. Write `nix/services/<name>.nix`:
   - For anything behind HTTPS, add a `modules.haproxy.vhosts.<name>` block (see [HTTPS](architecture.md#https)).
   - If it keeps state, add `services.backups.jobs.<name>.source` (see [Backups](backups.md)).
   - For a database, declare `modules.databases.postgresql.<role>` or `modules.databases.redis.<name>` with `password` set to its sops secret (`config.sops.secrets."postgresql/<role>"`). A Redis instance also needs a `port` no other instance uses. Add the secret to `faithplate-freeman` in `secrets/registry.nix`.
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

Domains that HAProxy serves through hand-written rules (`modules.haproxy.acls`) instead of a vhost, like Synapse's, go in `modules.haproxy.httpsDomains` so the certificate check still covers them. HAProxy evaluates `http-request` rules before `use_backend` ones whatever their order, so the module groups the lines by directive and drops comments.

Domains that aren't HTTPS, like the Minecraft server, go straight into `modules.dns.domains`.

## Terraform

The state is local: `terraform/terraform.tfstate`, next to `terraform.tfvars` with the Hetzner and Cloudflare tokens. Both are gitignored and should stay `chmod 600`.

```bash
cd terraform
tofu plan
tofu apply
```

The servers have delete and rebuild protection on. To remove a server, turn protection off in `servers.tf` and apply that first.
