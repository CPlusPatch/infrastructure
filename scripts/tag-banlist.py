#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.12"
# ///
"""Tags addresses with their origin AS, owner, country and network type.

Given ranges, prints them tagged. Otherwise tags banlist-data.nix, its untagged addresses unless --all."""

import argparse
import bisect
import collections
import gzip
import ipaddress
import json
import re
import sys
import time
import urllib.request
from dataclasses import dataclass
from pathlib import Path
from typing import Literal

type Network = ipaddress.IPv4Network | ipaddress.IPv6Network
type Kind = Literal[
    "cloud",
    "company",
    "crawler",
    "hosting",
    "isp",
    "mobile",
    "transit",
    "content",
    "enterprise",
    "education",
    "government",
    "non-profit",
    "services",
    "unknown",
]

BANLIST = Path(__file__).resolve().parent.parent / "nix/services/banlist-data.nix"
CACHE = Path.home() / ".cache/tag-banlist"
SOURCES = {
    "ip2asn-v4.tsv": "https://iptoasn.com/data/ip2asn-v4.tsv.gz",
    "ip2asn-v6.tsv": "https://iptoasn.com/data/ip2asn-v6.tsv.gz",
    "peeringdb.json": "https://www.peeringdb.com/api/net?fields=asn,info_type",
}

# PeeringDB has no type for most of these, or calls clouds and hosts "Content"
KINDS: dict[int, Kind] = {
    **dict.fromkeys(
        [
            16509,
            14618,
            8075,
            8070,
            396982,
            15169,
            19527,
            37963,
            45102,
            134963,
            45090,
            132203,
            55990,
            136907,
            38365,
            137718,
            150436,
            55992,
            59019,
            137280,
            135377,
            45062,
            137263,
            31898,
            36351,
            13335,
        ],
        "cloud",
    ),
    **dict.fromkeys([13414, 35995, 63179, 32934, 63293, 54115, 714, 63194, 63593, 24429, 396986], "company"),
    **dict.fromkeys([209366, 218653], "crawler"),
    **dict.fromkeys(
        [
            21859,
            62610,
            60781,
            28753,
            30633,
            205544,
            27411,
            32613,
            57043,
            212504,
            135120,
            9009,
            9123,
            24940,
            16276,
            14061,
            20473,
            197992,
            214216,
            200546,
            17561,
            393889,
            207449,
            153671,
            912,
            214266,
            54994,
            142014,
            213169,
            139259,
            7536,
        ],
        "hosting",
    ),
    **dict.fromkeys([4134, 7018, 1221, 7713, 12389, 11404, 9304, 8151, 29226, 55821, 263387, 328452], "isp"),
    **dict.fromkeys([25159, 36925], "mobile"),
}
PEERINGDB_KINDS: dict[str, Kind] = {
    "Cable/DSL/ISP": "isp",
    "NSP": "transit",
    "Content": "content",
    "Enterprise": "enterprise",
    "Educational/Research": "education",
    "Government": "government",
    "Non-Profit": "non-profit",
    "Network Services": "services",
}

IDC_NAME = re.compile(r"idc|data ?cent", re.IGNORECASE)
MOBILE_NAME = re.compile(r"mobile|cellular|wireless|gprs|\bcmnet\b|telkomsel", re.IGNORECASE)
HOSTING_NAME = re.compile(r"hosting|host\b|server|datacenter|vps|cloud|colo|dedicated", re.IGNORECASE)
# Chinese registry entries often give an address or a city instead of a company name
OWNER_IS_HANDLE = re.compile(
    r"^No\.|Road|Street|Avenue|Building|Province|^[A-Z][a-z]+$|^China (Telecom|Unicom)"
)
RIPE_HANDLE = re.compile(r"^[A-Z0-9]+(-[A-Z0-9]+)* (?=\S)")
ENTRY = re.compile(r'^(\s*)"([0-9a-fA-F.:]+/\d+)"(\s*#.*)?$')


@dataclass(frozen=True)
class Origin:
    asn: int
    country: str
    name: str


@dataclass(frozen=True)
class Route:
    start: int
    end: int
    origin: Origin


@dataclass(frozen=True)
class Table:
    starts: list[int]
    routes: list[Route]


def fetch(name: str) -> Path:
    path = CACHE / name
    if path.exists() and time.time() - path.stat().st_mtime < 86400:
        return path

    CACHE.mkdir(parents=True, exist_ok=True)
    request = urllib.request.Request(SOURCES[name], headers={"User-Agent": "tag-banlist"})
    with urllib.request.urlopen(request, timeout=300) as response:
        data: bytes = response.read()
    path.write_bytes(gzip.decompress(data) if SOURCES[name].endswith(".gz") else data)
    return path


def load_table(path: Path) -> Table:
    routes = []
    for line in path.read_text().splitlines():
        start, end, asn, country, name = line.split("\t")
        origin = Origin(int(asn), country, name)
        routes.append(Route(int(ipaddress.ip_address(start)), int(ipaddress.ip_address(end)), origin))

    return Table([route.start for route in routes], routes)


def origins(table: Table, net: Network) -> collections.Counter[Origin]:
    """Addresses of net per origin announcing them."""
    low, high = int(net.network_address), int(net.broadcast_address)
    found: collections.Counter[Origin] = collections.Counter()

    i = max(bisect.bisect_right(table.starts, low) - 1, 0)
    while i < len(table.routes) and table.routes[i].start <= high:
        route = table.routes[i]
        if route.end >= low and route.origin.asn != 0:
            found[route.origin] += min(route.end, high) - max(route.start, low) + 1
        i += 1

    return found


def kind(origin: Origin, peeringdb: dict[int, str]) -> Kind:
    if origin.asn in KINDS:
        return KINDS[origin.asn]
    if IDC_NAME.search(origin.name):
        return "hosting"
    if MOBILE_NAME.search(origin.name):
        return "mobile"
    if HOSTING_NAME.search(origin.name):
        return "hosting"

    return PEERINGDB_KINDS.get(peeringdb.get(origin.asn, ""), "unknown")


def owner(name: str) -> str:
    handle, label = name.split(" - ", 1) if " - " in name else ("", name)
    if handle and OWNER_IS_HANDLE.search(label):
        label = handle
    if not handle:
        label = RIPE_HANDLE.sub("", label)

    return re.sub(r"\s+", " ", label).strip().rstrip(".,")


def tag(found: collections.Counter[Origin], peeringdb: dict[int, str]) -> str:
    if not found:
        return "not routed"

    origin = found.most_common(1)[0][0]
    others = len({o.asn for o in found} - {origin.asn})
    text = f"AS{origin.asn}, {owner(origin.name)}, {origin.country}, {kind(origin, peeringdb)}"
    return text + (f" (and {others} more)" if others else "")


def tag_all(addresses: set[str]) -> dict[str, str]:
    tables = {4: load_table(fetch("ip2asn-v4.tsv")), 6: load_table(fetch("ip2asn-v6.tsv"))}
    networks = json.loads(fetch("peeringdb.json").read_text())["data"]
    peeringdb: dict[int, str] = {network["asn"]: network["info_type"] for network in networks}

    tags = {}
    for address in addresses:
        net = ipaddress.ip_network(address)
        tags[address] = tag(origins(tables[net.version], net), peeringdb)

    return tags


def retag(lines: list[str], tags: dict[str, str]) -> list[str]:
    result = []
    for line in lines:
        match = ENTRY.match(line)
        if match and match[2] in tags:
            line = f'{match[1]}"{match[2]}" # {tags[match[2]]}'
        result.append(line)

    return result


def banned(lines: list[str]) -> list[tuple[str, str]]:
    """Address and tag of each entry in the top-level ips list."""
    entries, inside = [], False
    for line in lines:
        if line == "  ips = [":
            inside = True
        elif line == "  ];":
            inside = False
        elif inside and (match := ENTRY.match(line)):
            entries.append((match[2], (match[3] or "").strip().removeprefix("#").strip()))

    return entries


def parse_ranges(words: list[str]) -> list[str]:
    """Normalized ranges, in order and without duplicates. Raises ValueError on an invalid one."""
    ranges = (str(ipaddress.ip_network(word, strict=False)) for word in words)
    return list(dict.fromkeys(ranges))


def read_ranges(arguments: list[str]) -> list[str]:
    """The ranges given as arguments, with - for one per line on stdin (# starts a comment)."""
    words = []
    for argument in arguments:
        if argument != "-":
            words.append(argument)
            continue

        for line in sys.stdin:
            word = line.split("#", 1)[0].strip().split(maxsplit=1)
            words.extend(word[:1])

    return parse_ranges(words)


def main() -> None:
    parser = argparse.ArgumentParser(description=(__doc__ or "").splitlines()[0])
    parser.add_argument(
        "ranges",
        nargs="*",
        metavar="RANGE",
        help="tag these addresses or ranges and print them instead, - reads them from stdin",
    )
    parser.add_argument("--all", action="store_true", help="retag every address, replacing existing tags")
    parser.add_argument(
        "--print",
        metavar="FORMAT",
        help="print the addresses with this format instead of saving, e.g. '    client_ip {address} # {tag}'",
    )
    args = parser.parse_args()

    try:
        (args.print or "").format(address="", tag="")
    except (KeyError, IndexError, ValueError) as error:
        parser.error(f"--print takes {{address}} and {{tag}}: {error!r}")

    if args.ranges:
        try:
            ranges = read_ranges(args.ranges)
        except ValueError as error:
            parser.error(str(error))

        tags = tag_all(set(ranges))
        for address in ranges:
            print((args.print or "{address} # {tag}").format(address=address, tag=tags[address]))
        return

    lines = BANLIST.read_text().splitlines()
    matches = [match for line in lines if (match := ENTRY.match(line))]
    untagged = {match[2] for match in matches if args.all or not match[3]}
    new = retag(lines, tag_all(untagged)) if untagged else lines

    if args.print:
        for address, tag_text in banned(new):
            print(args.print.format(address=address, tag=tag_text))
        return

    BANLIST.write_text("\n".join(new) + "\n")
    print(f"tagged {sum(a != b for a, b in zip(lines, new))} addresses in {BANLIST}")


if __name__ == "__main__":
    main()
