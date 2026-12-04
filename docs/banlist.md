# Banlist

`nix/services/banlist-data.nix` lists scrapers and scanners to keep out, with each address tagged by its origin AS, owner, country and network type. `nix/services/banlist.nix` enforces it on `faithplate`.

| Entry | What happens |
|-------|--------------|
| IPs and ranges | Dropped by the nftables table `inet banlist`, on ports 80 and 443 only, so mail from listed cloud providers still arrives |
| Paths (shell globs, matched from the start of the path) | Empty 404 |
| User agents (case-insensitive regex), headers, Google's crawlers from Google's addresses | Connection closed without an answer, unlogged |
| Banned crawlers asking for `robots.txt` | A `robots.txt` that disallows everything |

Nothing tells a bot it's blocked, so it has no reason to come back disguised.

Each kind of ban goes to its own HAProxy backend (`banlist-paths`, `banlist-agents`, and so on). `banlist-metrics` exports the firewall's drop counters through node_exporter. The HAProxy dashboard's "Bots and scrapers" section counts both.

## Updating it

1. Edit `nix/services/banlist-data.nix`.
2. Tag new addresses with `scripts/tag-banlist.py`.
3. Deploy `faithplate`. The build checks both the nftables ruleset and HAProxy's config.

| `tag-banlist.py` option | Does |
|-------------------------|------|
| `--all` | Refreshes every tag |
| `--print FORMAT` | Prints the list in another format |
| ranges as arguments, or `-` for stdin | Tags and prints those ranges instead |

`nft list table inet banlist` shows what's loaded.

The [request log](monitoring.md#request-log) is where to find new bots.
