"""Pure functions over IP networks."""

from collections.abc import Iterable
from ipaddress import IPv4Network, IPv6Network, collapse_addresses, ip_network

from banlist.model import Network


def parse_network(text: str) -> Network:
    """Parse a CIDR or a bare address (as a /32 or /128). Host bits set is an error."""
    return ip_network(text, strict=True)


def sort_key(network: Network) -> tuple[int, int, int]:
    return (network.version, int(network.network_address), network.prefixlen)


def find_overlaps(networks: Iterable[Network]) -> list[tuple[Network, Network]]:
    """Pairs (outer, inner) where outer strictly contains inner. Equal networks aren't a pair."""
    overlaps: list[tuple[Network, Network]] = []
    # Open networks, each inside the one before it
    stack: list[Network] = []

    for network in sorted(set(networks), key=sort_key):
        while stack and (
            stack[-1].version != network.version
            or int(stack[-1].broadcast_address) < int(network.network_address)
        ):
            stack.pop()

        overlaps.extend((outer, network) for outer in stack)
        stack.append(network)

    return overlaps


def collapse(networks: Iterable[Network]) -> list[Network]:
    """Merge adjacent and contained networks, IPv4 first."""
    listed = list(networks)
    v4 = [network for network in listed if isinstance(network, IPv4Network)]
    v6 = [network for network in listed if isinstance(network, IPv6Network)]

    return [*collapse_addresses(v4), *collapse_addresses(v6)]
