# Banlist

The data lives in `nix/services/banlist/`. `nix/services/banlist.nix` renders it with the `banlist` tool (`tools/banlist/`) and enforces it on `faithplate`.

## Data

| File | Holds |
|------|-------|
| `rules.toml` | The rules: what each one matches and its action, and the published address lists they import |
| `ips.txt`, `paths.txt`, `agents.txt`, `googlebot-agents.txt` | The lists the rules point to |
| `asns.toml` | The kind of the ASNs that ip2asn and PeeringDB get wrong, and a name where the registry gives a handle |
| `banlist.lock.json` | Each range's AS, owner, country, kind and cloud service, the ranges of each banned AS and the imported ranges, written by `banlist update` |

The imports are the crawler addresses Google, OpenAI, Bing, Apple and Common Crawl publish. The `addresses` rule drops GPTBot, Bingbot, Applebot and CCBot addresses in the firewall. The `googlebot` rule drops Google's crawler user agents only when they come from Google's addresses. A rule's `match.ips.asns` bans every range an AS announces.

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
2. Run `banlist update nix/services/banlist`. It downloads ip2asn, PeeringDB and the range files of AWS, Google Cloud and Azure (cached for a day in `~/.cache/banlist`), retags every listed range in the lock and prints the tags that changed. It also refreshes the ranges of banned ASes and imports, and fails if an import is empty.
3. Run `banlist check nix/services/banlist`. It fails on errors, like an AS or import missing from the lock, and prints warnings, like ranges that aren't routed. `nix flake check` runs it too.
4. Deploy `faithplate`. The build checks both the nftables ruleset and HAProxy's config.

`banlist tag RANGE...` prints the tags of ranges without writing anything, and `-` reads them from stdin. Add `--data nix/services/banlist` to use `asns.toml`.

A tag ends with the cloud service and region when a cloud publishes the range or ranges inside it, like `EC2 us-east-1 (and 3 more)`. The count is the other service and region pairs the range overlaps.

`banlist show DIR` prints every listed range with its tag from the lock. `banlist stats DIR` counts them by kind, country and AS (`--top N` limits the country and AS rows, 10 by default). Neither uses the network.

`banlist collapse DIR` merges listed ranges that are adjacent or nested and have the same AS, owner, country, kind and cloud service. It keeps the comment of the first merged line, deletes the other lines and updates the lock to match. Ranges that aren't routed never merge.

`banlist asn DIR AS17621` lists the routes of an AS and whether the lists cover each one. The covered ranges include the ranges of banned ASes and imports. The last line gives the share of addresses listed and the rules that ban the AS.

`banlist render TARGET DATA_DIR --out OUT` writes what a target loads, and `nix/services/banlist.nix` uses `nftables` and `haproxy-nix`.

`banlist render caddy DATA_DIR --out OUT` writes `OUT/banlist.caddy`, a file to import inside a Caddy site block:

```caddyfile
example.com {
	import /path/to/banlist.caddy
}
```

Caddy has no firewall layer, so a `firewall-drop` rule needs `fallback = "abort"`, `"silent-drop"` or `"not-found"`, or `targets` that leaves out `caddy`. `render` fails otherwise. `abort` closes the connection and Caddy logs the request. `silent-drop` closes it the same way but skips the log.

`nft list table inet banlist` shows what's loaded.

The [request log](monitoring.md#request-log) is where to find new bots.
