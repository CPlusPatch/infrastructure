# banlist

`banlist` keeps a list of bad bots (addresses, paths, user agents and headers) and renders it as config for nftables, HAProxy or Caddy. It needs Python 3.13 and nothing outside the standard library.

## Install

With Nix:

```sh
nix run github:CPlusPatch/infrastructure#banlist -- check ./banlist
```

With pipx:

```sh
pipx install "git+https://github.com/CPlusPatch/infrastructure#subdirectory=tools/banlist"
```

## Data directory

Every command takes a data directory, laid out like this:

| File | Holds | Written by |
|------|-------|------------|
| `rules.toml` | The rules and the address lists they import | You |
| List files, like `ips.txt` | The entries a rule matches | You, and `collapse` |
| `asns.toml` | Optional corrections to the kind and name of an AS | You |
| `banlist.lock.json` | The tag of each listed range, the routes of banned ASes and the imported ranges | `update` and `collapse` |

The lock works like `flake.lock`: `update` is the only command that fills it from the network, and `render` reads it offline. Commit it next to the rules.

A minimal setup:

```toml
# rules.toml
[[rule]]
name = "addresses"
action = "firewall-drop"
ports = [80, 443]
match.ips = { file = "ips.txt" }

[[rule]]
name = "paths"
action = "not-found"
match.paths = { file = "paths.txt" }
```

```sh
banlist update ./banlist
banlist check ./banlist
banlist render nftables ./banlist --out ./out --interface eth0
```

## List files

One entry per line. A line starting with `#` is a comment, and so is ` # ...` at the end of a line.

| Match | Entry |
|-------|-------|
| `ips` | An address or CIDR range, IPv4 or IPv6 |
| `paths` | A path starting with `/` or `*`. `*` matches any characters, and the pattern must match the whole path, ignoring case |
| `agents` | A case-insensitive substring of the `User-Agent` header |
| `ips.asns` | An AS number, like `17621` or `AS17621` |

## rules.toml

Each `[[rule]]` has these keys:

| Key | Value |
|-----|-------|
| `name` | Unique, matching `[a-z][a-z0-9-]*`. Names the generated sets, ACLs, backends and matchers |
| `action` | `firewall-drop`, `silent-drop`, `not-found` or `allow`. Optional, but every target except `caddy` needs it |
| `enabled` | `false` leaves the rule out of every target and out of `asn` coverage. Its files, ASes and imports are still checked and locked. Defaults to `true` |
| `ports` | Ports to drop on. Required with `firewall-drop` and only allowed there |
| `match` | What a request must match. Every part given must hold |
| `unless.headers` | Headers that exempt a request, as `[{ name, value }]` |
| `robots` | `true` answers `/robots.txt` with a file that disallows everything, for requests the rule matches. Only `haproxy` writes it. Ignored on `allow`, so a rule can switch between `allow` and a block by its action alone |
| `targets` | The targets that handle the rule. Leave it out for every target that supports it |

The actions:

| Action | Effect |
|--------|--------|
| `firewall-drop` | Packets from the addresses are dropped on the given ports |
| `silent-drop` | The connection is closed without an answer, and the request isn't logged |
| `not-found` | An empty 404 |
| `allow` | Traffic the rule matches skips every block rule, wherever the rule sits. `ports` isn't allowed with it |

`match` takes any of these:

| Key | Value |
|-----|-------|
| `ips` | `{ file, asns, import }`, at least one of them. `asns` bans every route the AS numbers announce, given as a list or as `{ file }`. `import` names `[import.X]` tables |
| `paths` | `{ file }`, or the entries as a list |
| `agents` | `{ file }`, or the entries as a list, like `["Applebot"]` |
| `headers` | `[{ name, value }]`. A `value` of `*` matches any value, anything else is a case-insensitive exact match |

An import fetches the addresses an operator publishes:

```toml
[import.googlebot]
url = "https://developers.google.com/static/search/apis/ipranges/googlebot.json"
format = "prefixes-json"
```

`prefixes-json` is the only format: `{"prefixes": [{"ipv4Prefix": ...} or {"ipv6Prefix": ...}]}`, as Google, OpenAI, Bing, Apple and Common Crawl publish it.

## asns.toml

ip2asn and PeeringDB sometimes give an AS the wrong kind, or a registry handle instead of a name. `asns.toml` overrides them, keyed by AS number:

```toml
[17621]
kind = "isp"
name = "China Unicom Shanghai"
```

`kind` is required and is one of `cloud`, `company`, `crawler`, `hosting`, `isp`, `mobile`, `transit`, `content`, `enterprise`, `education`, `government`, `non-profit`, `services` or `unknown`. `name` is optional.

## Commands

| Command | Does | Network |
|---------|------|---------|
| `check DIR` | Validates the data. Fails on errors, like an AS or import missing from the lock, and warns about ranges that aren't routed | No |
| `update DIR` | Tags every listed range, fetches the routes of banned ASes and the imports, and rewrites the lock. Prints the tags that changed | Yes |
| `render TARGET DIR --out OUT` | Writes the files for one target. `--interface IF` is required for `nftables` | No |
| `tag RANGE...` | Prints the AS, owner, country, kind and cloud service of ranges. `-` reads them from stdin, `--data DIR` applies `asns.toml` | Yes |
| `show DIR` | Prints every listed range with its tag | No |
| `stats DIR` | Counts the listed ranges by kind, country and AS. `--top N` limits the country and AS rows (10 by default) | No |
| `collapse DIR` | Merges adjacent or nested ranges with the same AS, owner, country, kind and cloud service, keeping the first line's comment, and updates the lock. Ranges that aren't routed never merge | No |
| `asn DIR AS` | Lists the routes of an AS and whether the rules cover each one, then the share covered | Yes |

Tags come from [ip2asn](https://iptoasn.com/), [PeeringDB](https://www.peeringdb.com/) and the published ranges of AWS, Google Cloud and Azure. Downloads are cached for 24 hours in `$XDG_CACHE_HOME/banlist` (`~/.cache/banlist` by default). If a download fails, the older copy is used with a warning.

A tag ends with the cloud service and region when the range is published by a cloud, like `EC2 us-east-1 (and 3 more)`. The count is the other service and region pairs the range overlaps.

## Targets

`render` checks every rule first and fails on any it can't render, so a rule is never dropped without a message. A target skips actions another layer handles, unless the rule lists it in `targets`. A rule without an `action` fails on every target except `caddy`.

| Target | Handles | Skips |
|--------|---------|-------|
| `nftables` | `firewall-drop` on `ips`, and `allow` (only its `ips`) | `silent-drop`, `not-found` |
| `haproxy` | `silent-drop`, `not-found` and `allow` on any match | `firewall-drop` |
| `haproxy-nix` | Same as `haproxy` | `firewall-drop` |
| `caddy` | Every rule, whatever its action, on any match | Nothing |

### nftables

Writes `banlist.nft` with the table `inet banlist`, which replaces itself when loaded. It drops TCP and UDP to the rule's ports on `--interface`, before filter chains at priority 0. Each rule gets a set and a counter per family, named `dropped_<rule>_ipv4` and `dropped_<rule>_ipv6`, with `-` in the rule name turned into `_`.

An `allow` rule accepts its `ips` in the same table, before any drop, and counts them in `allowed_<rule>_<family>`. An allow rule with other matches still accepts every listed address. An accept only ends the banlist chain, so other tables can still filter the packet.

```sh
nft -f out/banlist.nft
```

### haproxy

Writes pattern files, `frontend.cfg` with the ACLs and `use_backend` lines, `backends.cfg` with one `banlist-<rule>` backend per rule, and `robots.txt`. An `allow` rule becomes an `http-request set-var(txn.banlist_allow)` line, and every `use_backend` line, `robots` ones included, is skipped when the variable is set. The config refers to the other files by their absolute path under `--out`, so render to where HAProxy will read them. Load `frontend.cfg` inside your frontend and `backends.cfg` at the top level, for example by pasting them in or with your config tooling.

### haproxy-nix

Only the pattern files: `<rule>.ips`, `<rule>.paths` and `<rule>.agents`. It's for setups that write the ACLs themselves, like a NixOS module that reads `rules.toml`.

### caddy

Writes `banlist.caddy` with one named matcher, `@banlist-<rule>`, per rule, in `rules.toml` order. It ignores actions, so every enabled rule is written, `firewall-drop` and `allow` rules too. An `allow` rule is a plain matcher like the others, so put its `handle` first in your own `route`. Robots files are left to you.

```caddyfile
example.com {
	route {
		import /path/to/banlist.caddy

		handle @banlist-friends {
			reverse_proxy localhost:8080
		}

		handle @banlist-paths {
			respond 404
		}
	}
}
```

`render` fails on lists Caddy can't express safely: an empty `ips` or `agents` list (it would match everyone), a backtick in an entry, or the same header name twice in one rule.
