# Banlist

The data lives in `nix/services/banlist/`. `nix/services/banlist.nix` renders it with the [`banlist` tool](../tools/banlist/README.md) and enforces it on `faithplate`. The tool's README covers the file formats, commands and targets.

## Data

| File | Holds |
|------|-------|
| `rules.toml` | The rules: what each one matches and its action, and the published address lists they import |
| `ips.txt`, `paths.txt`, `agents.txt` | The lists the rules point to |
| `banned-asns.txt` | The ASes the `addresses` rule bans whole, with each one's owner, country, kind and route count as a comment |
| `asns.toml` | The kind of the ASNs that ip2asn and PeeringDB get wrong, and a name where the registry gives a handle |
| `banlist.lock.json` | Each range's AS, owner, country, kind and cloud service, the ranges of each banned AS and the imported ranges, written by `banlist update` |

The imports are the crawler addresses Google, OpenAI, Bing, Apple, DuckDuckGo and Common Crawl publish. The `addresses` rule drops GPTBot and CCBot addresses in the firewall.

| Entry | What happens |
|-------|--------------|
| IPs and ranges | Dropped by the nftables table `inet banlist`, on ports 80 and 443 only, so mail from listed cloud providers still arrives |
| Paths | Empty 404 |
| User agents, headers, blocked categories | Connection closed without an answer, unlogged |
| Banned crawlers asking for `robots.txt` | A `robots.txt` that disallows everything |

Nothing tells a bot it's blocked, so it has no reason to come back disguised.

Each kind of ban goes to its own HAProxy backend (`banlist-paths`, `banlist-agents`, and so on). `banlist-metrics` exports the firewall's drop counters through node_exporter. The HAProxy dashboard's "Bots and scrapers" section counts both.

## Search engines and link previews

Each of these has a rule in `rules.toml` whose `action` is `allow` or `silent-drop`. All of them block by default. An allow rule beats every block rule, including the firewall's `addresses`.

| Rule | Matches |
|------|---------|
| `google` | Its crawler agents from its published ranges (common and special crawlers) |
| `bing` | Bingbot from its published ranges |
| `apple` | Applebot from its published ranges |
| `duckduckgo` | DuckDuckBot from its published ranges |
| `telegram` | TelegramBot from AS62041 |
| `baidu` | Baiduspider from anywhere |
| `discord` | Discordbot from anywhere |
| `slack` | Slackbot and Slack-ImgProxy from anywhere |

Baidu, Discord and Slack publish no addresses, and Baidu crawls from Chinese ISPs, so anyone sending their user agent gets past every block rule while they're allowed.

Meta and X have two rules each. `meta-block` and `twitter-block` drop every request from their ASes, AI crawlers included. Set `enabled = true` on `meta-allow` or `twitter-allow` to let only their link preview agents through.

Disabled rules are still checked and locked, so a switch needs no `banlist update`.

## Updating it

1. Edit the files in `nix/services/banlist/`.
2. Run `banlist update nix/services/banlist`. It retags every listed range in the lock and prints the tags that changed.
3. Run `banlist check nix/services/banlist`. `nix flake check` runs it too.
4. Deploy `faithplate`. The build checks both the nftables ruleset and HAProxy's config.

`nix/services/banlist.nix` renders the `nftables` and `haproxy-nix` targets and writes the HAProxy ACLs itself from `rules.toml`.

`nft list table inet banlist` shows what's loaded.

The [request log](monitoring.md#request-log) is where to find new bots.
