<div align="center">
    <a href="https://cpluspatch.com">
        <picture>
            <img src="https://raw.githubusercontent.com/CPlusPatch/CPlusPatch/main/assets/minecraft_title.png" alt="CPlusPatch Logo" height="110" />
        </picture>
    </a>
</div>


<h2 align="center">
  <strong><code>infra</code></strong>
</h2>

Configuration for my servers on Hetzner Cloud, deployed with [Colmena](https://colmena.cli.rs/), with servers and DNS managed by [OpenTofu](https://opentofu.org).

| Host | Data |
|------|--------------|
| `faithplate` | Everything public: HAProxy, Email, Matrix, Nextcloud, Immich, Keycloak, Vaultwarden, Grafana, ntfy... |
| `freeman` | Databases (PostgreSQL, Redis, ClickHouse), monitoring, Atuin shell history sync and screenshot hosting |
| `eli` | Minecraft server(s) |

```bash
nix develop                         # or let direnv do it
nix flake check                     # build every host and run the config checks
colmena apply --on faithplate       # deploy one host
```

## Docs

| Page | Covers |
|------|--------|
| [Hosts](docs/hosts.md) | The servers, the WireGuard mesh, `kleiner`, adding a host |
| [Architecture](docs/architecture.md) | Repository layout, the hive, HTTPS, DNS, databases, build checks |
| [Deploying](docs/deploying.md) | Colmena, rollbacks, updating inputs, adding a service, Terraform |
| [Secrets](docs/secrets.md) | sops files, the registry and its checks |
| [Monitoring](docs/monitoring.md) | Dashboards, the request log, alerts, the public status feed |
| [Banlist](docs/banlist.md) | Blocking scrapers and scanners |
| [Backups](docs/backups.md) | restic and pgBackRest, and restoring from them |
| [Upgrading PostgreSQL](docs/postgresql-upgrade.md) | Major version upgrades on `freeman` |
| [Minecraft](docs/minecraft.md) | The server on `eli` |
| [Maintenance](docs/maintenance.md) | Health checks, retention, certificates, rebooting |
| [Security](docs/security.md) | The cryptography each part uses |

## License

This project is currently licensed under an "All Rights Reserved" license. I will make it properly FOSS, but I need to figure out the best license and I don't have time to do that right now.
