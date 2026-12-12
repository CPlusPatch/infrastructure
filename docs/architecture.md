# Architecture

## Repository layout

```
assets/                Modpacks (.mrpack) and server icons
html/                  Error pages and the bot challenge page, built into the cpluspatch-pages package
nix/
  features/            Building blocks every host gets: VM hardware, networking, SSH, Tailscale, the shell, the monitoring agent
  hosts/
    base/              Configuration shared by all hosts
    <host>/            Host-specific config: the services it runs, its host ID
  modules/             Custom modules with options: backups, databases, dns, endpoints, haproxy, secrets
  packages/            Local packages
  services/            One file per service, imported by the host that runs it
scripts/
  new-host-key.sh      Generates a new host's age key before it's installed
  check-secrets.sh     Checks the sops files against the registry, run by nix flake check
secrets/               Sops files, one per group of hosts
  registry.nix         Which secrets each file holds, and which hosts can read it
terraform/             Hetzner servers and Cloudflare DNS
flake.nix              Inputs, the Colmena hive, checks, dev shell, formatter
```

## The hive

`flake.nix` defines one Colmena node per host. Every node gets the modules in `defaults` (disko, sops-nix, the base config) plus its own list. A host's `default.nix` mostly lists the services it runs.

## Host data from Terraform

Terraform writes each server's addresses to `terraform/nixos-vars.json`. The flake passes that file to every module as the `infra` argument, so a service can say `infra.ips.freeman` instead of hardcoding an address. `nix/features/hetzner-network.nix` uses it for each host's static IPs.

## Other hosts' settings

Colmena passes every host's configuration as `nodes`, so a service can read a value from the host that owns it instead of repeating it.

A service that other hosts connect to declares its port in `modules.endpoints.<name>` (`nix/modules/endpoints.nix`). The firewall opens it to the servers, and to the non-server peers in `clients`. Consumers read its address from the host that runs it, like `nodes.eli.config.modules.endpoints.garage-s3.url`.

## HTTPS

HAProxy on `faithplate` terminates TLS for everything and routes by host name. The module is `nix/modules/haproxy.nix`. Site-wide rules (redirects, certificates, the services on `kleiner`) are in `nix/services/haproxy.nix`. Most services declare a vhost:

```nix
modules.haproxy.vhosts.vaultwarden = {
    domain = "vault.cpluspatch.com";
    server = "127.0.0.1:8222";
};
```

That one block creates the routing rule, the backend and the DNS record.

Certificates come from two Let's Encrypt wildcards, issued with DNS challenges through a Cloudflare API token:

- `*.cpluspatch.com` and `*.lgs.cpluspatch.com`
- `cpluspatch.dev` and `*.cpluspatch.dev`

The build fails if a domain isn't covered by a certificate, so a vhost like `a.b.cpluspatch.com` needs its own cert first. The mail server has its own certificate for `faithplate.infra.cpluspatch.com`. The TLS settings are in [security.md](security.md#tls).

A vhost with `protected = true` makes browsers solve a proof-of-work challenge before reaching it, like Anubis. It's for services that scrapers hammer, and doesn't affect API clients, which don't claim to be Mozilla. No vhost uses it at the moment.

Bots are kept out by the [banlist](banlist.md).

## DNS

Services add their domains to `modules.dns.domains`. The flake collects them into its `domains` output, and `terraform/domains.json` is a copy of that. Terraform turns each entry into a CNAME to `<host>.infra.cpluspatch.com`. `nix flake check` fails when the JSON is out of date.

Mail records (MX, SPF, DKIM, DMARC, autodiscovery) and the Minecraft SRV record are written by hand in `terraform/dns.tf`.

## Databases

Services declare the PostgreSQL role, Redis instance and ClickHouse user they use in `modules.databases` (`nix/modules/databases.nix`), and read the host and port back from it. `freeman` collects the declarations from every host:

- PostgreSQL creates a role and a database of the same name for each.
- Redis runs one instance per declaration, with its backup job.
- ClickHouse accepts each user only from the host that declared it.
- `postgresql-set-passwords` sets each role's password from its secret on every boot and deploy.

A rebuilt `freeman` only needs its data restored, or nothing at all for a fresh start.

## Build-time checks

`nix flake check` builds every host. The build validates:

- the HAProxy config, with warnings counted as errors
- the Prometheus config and alert rules, and the Alertmanager config
- the banlist's nftables ruleset
- the domains file
- the secrets, see [Secrets](secrets.md#checks)

If it passes, the config is at least well-formed.
