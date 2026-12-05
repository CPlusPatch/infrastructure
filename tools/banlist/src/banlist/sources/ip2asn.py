"""The ip2asn tables from iptoasn.com: which AS announces each address range."""

import bisect
from collections import Counter
from dataclasses import dataclass
from ipaddress import IPv4Address, IPv6Address, ip_address, summarize_address_range
from pathlib import Path

from banlist.model import Network, Origin
from banlist.ranges import collapse, sort_key
from banlist.sources import SourceError, decode

SOURCES = {
    4: ("ip2asn-v4", "https://iptoasn.com/data/ip2asn-v4.tsv.gz"),
    6: ("ip2asn-v6", "https://iptoasn.com/data/ip2asn-v6.tsv.gz"),
}


@dataclass(frozen=True)
class Route:
    start: int
    end: int
    origin: Origin


@dataclass(frozen=True)
class Table:
    starts: list[int]
    routes: list[Route]


def load_table(path: Path) -> Table:
    return parse_table(path.read_bytes(), path.name)


def parse_table(data: bytes, name: str) -> Table:
    routes: list[Route] = []

    for number, line in enumerate(decode(data, name).splitlines(), start=1):
        try:
            start, end, asn, country, name = line.split("\t")
            origin = Origin(int(asn), country, name)
            routes.append(Route(int(ip_address(start)), int(ip_address(end)), origin))
        except ValueError as error:
            msg = f"{name}:{number}: invalid line: {error}"
            raise SourceError(msg) from error

    return Table([route.start for route in routes], routes)


def origins(table: Table, network: Network) -> Counter[Origin]:
    """Addresses of the network per origin announcing them, without AS 0 (not routed)."""
    low, high = int(network.network_address), int(network.broadcast_address)
    found: Counter[Origin] = Counter()
    index = max(bisect.bisect_right(table.starts, low) - 1, 0)

    while index < len(table.routes) and table.routes[index].start <= high:
        route = table.routes[index]

        if route.end >= low and route.origin.asn != 0:
            found[route.origin] += min(route.end, high) - max(route.start, low) + 1

        index += 1

    return found


def networks_of(table: Table, version: int, asn: int) -> list[Network]:
    """The collapsed, sorted networks of the routes the AS originates; version is 4 or 6."""
    address = IPv4Address if version == 4 else IPv6Address
    networks = [
        network
        for route in table.routes
        if route.origin.asn == asn
        for network in summarize_address_range(address(route.start), address(route.end))
    ]

    return sorted(collapse(networks), key=sort_key)
