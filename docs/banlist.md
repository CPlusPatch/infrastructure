# Banlist

The data lives in `nix/services/banlist/`. `nix/services/banlist.nix` renders it with the `banlist` tool (`tools/banlist/`) and enforces it on `faithplate`.

## Data

| File | Holds |
|------|-------|
| `rules.toml` | The rules: what each one matches and its action |
| `ips.txt`, `paths.txt`, `agents.txt`, `googlebot-*.txt` | The lists the rules point to |
| `asns.toml` | The kind of the ASNs that ip2asn and PeeringDB get wrong, and a name where the registry gives a handle |
| `banlist.lock.json` | Each range's AS, owner, country and kind, written by `banlist update`. Nothing shows it yet |

List files have one entry per line, and `#` starts a comment. Agents are case-insensitive substrings. Paths are shell globs, matched from the start of the path.

| Entry | What happens |
|-------|--------------|
| IPs and ranges | Dropped by the nftables table `inet banlist`, on ports 80 and 443 only, so mail from listed cloud providers still arrives |
| Paths | Empty 404 |
| User agents, headers, Google's crawlers from Google's addresses | Connection closed without an answer, unlogged |
| Banned crawlers asking for `robots.txt` | A `robots.txt` that disallows everything |

Nothing tells a bot it's blocked, so it has no reason to come back disguised.

Each kind of ban goes to its own HAProxy backend (`banlist-paths`, `banlist-agents`, and so on). `banlist-metrics` exports the firewall's drop counters through node_exporter. The HAProxy dashboard's "Bots and scrapers" section counts both.

## Updating it

1. Edit the files in `nix/services/banlist/`.
2. Run `banlist update nix/services/banlist`. It downloads ip2asn and PeeringDB (cached for a day in `~/.cache/banlist`), retags every listed range in the lock and prints the tags that changed.
3. Run `banlist check nix/services/banlist`. It fails on errors and prints warnings, such as ranges that aren't routed. `nix flake check` runs it too.
4. Deploy `faithplate`. The build checks both the nftables ruleset and HAProxy's config.

`banlist tag RANGE...` prints the tags of ranges without writing anything, and `-` reads them from stdin. Add `--data nix/services/banlist` to use `asns.toml`.

`banlist render TARGET DATA_DIR --out OUT` writes what a target loads, and `nix/services/banlist.nix` uses `nftables` and `haproxy-nix`.

`nft list table inet banlist` shows what's loaded.

The [request log](monitoring.md#request-log) is where to find new bots.
