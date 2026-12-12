# Monitoring and alerts

`freeman` runs Prometheus, Alertmanager and the blackbox exporter. Every host runs `node_exporter` on its private address. Prometheus listens on port 9090 on `freeman`, reachable over the mesh, including from `kleiner` and `caroline`.

## Dashboards

[stats.cpluspatch.com](https://stats.cpluspatch.com), "Infrastructure" folder: Infrastructure, HAProxy, PostgreSQL, S3 (Garage) and Bot hunting (from the [request log](#request-log)).

They're provisioned from `nix/services/grafana-dashboards/` and read-only in the UI, so change the JSON in the repo. Dashboards made in the UI live in "General" and deploys don't touch them.

## What's collected

Probed from `freeman` every 20 seconds:

- every HTTPS vhost, taken from HAProxy's vhosts, so new services are picked up
- `matrix.cpluspatch.dev`
- the Minecraft port
- SMTP (STARTTLS on 25, over the mesh), and submission and IMAP over TLS (465, 993)
- SSH on `kleiner`, over the mesh

Scraped: node exporters, HAProxy, Garage, PostgreSQL, ClickHouse, every Redis server (through one `redis_exporter`) and Synapse. A service on another host is scraped when its `modules.endpoints` entry sets `metrics`. The PostgreSQL exporter includes the 50 most expensive queries from `pg_stat_statements`.

## Logs

HAProxy's log (`journalctl -u haproxy` on `faithplate`) only has errors: 5xx responses, failed connections, and responses that took over 2 seconds to start. Every request goes to the request log instead.

### Request log

Every request HAProxy logs is kept for 30 days in the `haproxy.requests` table of ClickHouse on `freeman`, with the client's AS number, AS name and country. It's for finding bots to [ban](banlist.md). The banlist's silent drops aren't in it.

- Vector on `faithplate` receives the requests from HAProxy and inserts them (`nix/services/request-log.nix`).
- The networks come from the iptoasn.com list, which `freeman` reloads every week (`nix/services/request-log-db.nix`).
- Query strings are stripped from the stored paths, as they can hold tokens.

## Alerts

The rules are in `nix/services/prometheus/rules.nix`:

| Alert | Fires when |
|-------|------------|
| `HostDown` | A node exporter can't be scraped for 3 minutes |
| `EndpointDown` | A probe has failed for 5 minutes |
| `MeshPeerDown` | `kleiner` hasn't answered on SSH over the mesh for 5 minutes (a warning, as it's sometimes off). `caroline` isn't probed, since it's a laptop |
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
| `PostgresConnectionsHigh` | Over 80% of `max_connections` in use for 10 minutes |
| `RedisDown` | A Redis server can't be reached by the exporter |
| `RedisMemoryHigh` | A Redis server uses over 10% of `freeman`'s memory for 15 minutes. Redis has no `maxmemory`, as eviction would drop Sharkey's queued jobs |
| `CertificateExpiringSoon` | A probed certificate expires in under 14 days (renewal normally happens at 30) |
| `ScrapeTargetDown` | Any other metrics endpoint is down for 10 minutes |

Alerts go to a private [ntfy](https://ntfy.sh) topic on ntfy.sh. Get its name with `sops decrypt --extract '["ntfy"]["topic"]' secrets/freeman.yaml` and subscribe to it in the app.

| Alert | ntfy priority |
|-------|---------------|
| Critical | urgent |
| Warning | default |
| Resolved | low |

Alertmanager has no exposed web UI and `amtool` isn't installed, so use its API on `freeman`:

```bash
# What's firing
curl -s localhost:9093/api/v2/alerts | jq '.[].labels'

# Silence an alert for two hours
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

## Public status feed

The status board on cpluspatch.com reads [static.cpluspatch.com/status.json](https://static.cpluspatch.com/status.json). `status-feed` (`nix/services/status-feed.nix`) rewrites it every 20 seconds on `faithplate`. It holds:

- whether each host's node exporter is up
- the number of firing alerts, without their names or descriptions
- for each public service, its last 30 results (10 minutes), plus its latest response time for probed ones

The services are an allowlist of public names in that file. The queries are fixed at build time: each series gets its public name as its only label and is aggregated by it, so no other label reaches the feed.

Prometheus and Grafana stay private. Prometheus' API would run any query, including expensive ones, and its labels hold private addresses, Redis URLs, unit names and mountpoints.

When a query fails, the previous file stays in place and `generatedAt` stops moving.
