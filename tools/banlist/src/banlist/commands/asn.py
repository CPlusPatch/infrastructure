"""banlist asn: shows how much of an AS's routes the lists cover."""

import bisect
import sys
from pathlib import Path

from banlist.classify.asns import load_asns
from banlist.classify.owner import owner
from banlist.commands.errors import report_errors
from banlist.commands.show import listed_ranges
from banlist.lock import LOCK_FILE, read_lock
from banlist.model import Lock, Network, Ruleset
from banlist.ranges import collapse
from banlist.rules import load_rules
from banlist.sources import ip2asn
from banlist.sources.cache import Fetch
from banlist.sources.cache import fetch as cached_fetch
from banlist.sources.load import load_sources


def run(directory: Path, asn: int, fetch: Fetch = cached_fetch) -> int:
    def action() -> int:
        loaded = load_rules(directory)
        ruleset = Ruleset(
            tuple(rule for rule in loaded.rules if rule.enabled and rule.action != "allow"),
            loaded.imports,
        )
        lock = read_lock(directory / LOCK_FILE)
        curated = load_asns(directory)
        sources = load_sources(fetch)
        tables = sorted(sources.tables.items())
        routes = [
            network
            for version, table in tables
            for network in ip2asn.networks_of(table, version, asn)
        ]

        if not routes:
            print(f"error: AS{asn} announces no routes", file=sys.stderr)

            return 1

        covered = _Coverage(_covered(ruleset, lock))
        listed = {4: [0, 0], 6: [0, 0]}
        full = partly = 0

        for route in routes:
            found = covered.addresses(route)
            listed[route.version][0] += found
            listed[route.version][1] += route.num_addresses

            if found == route.num_addresses:
                full += 1
                state = "listed"
            elif found:
                partly += 1
                state = f"partly listed ({_percent(found, route.num_addresses)}%)"
            else:
                state = "not listed"

            print(f"{route}  {state}")

        origin = next(
            route.origin for _, table in tables for route in table.routes if route.origin.asn == asn
        )
        name = curated[asn].name if asn in curated else None
        parts = [f"{full} of {len(routes)} routes listed, {partly} partly"]
        parts.extend(
            f"IPv{version} {_percent(found, total)}% of addresses listed"
            for version, (found, total) in listed.items()
            if total
        )
        parts.append(_ban(ruleset, asn))
        print(f"AS{asn} {name or owner(origin.name)}: {'; '.join(parts)}")

        return 0

    return report_errors(action)


def _percent(part: int, whole: int) -> int:
    """The integer percent, rounded down, but at least 1 for a non-empty part."""
    return max(1, part * 100 // whole) if part else 0


def _ban(ruleset: Ruleset, asn: int) -> str:
    names = [
        f'"{rule.name}"' for rule in ruleset.rules if rule.match.ips and asn in rule.match.ips.asns
    ]

    if not names:
        return "not banned by any rule"

    return f"banned by rule{'s' if len(names) > 1 else ''} {', '.join(names)}"


def _covered(ruleset: Ruleset, lock: Lock) -> list[Network]:
    """The listed ranges plus the ranges of the ASes and imports a rule references."""
    networks = listed_ranges(ruleset)

    for asn in sorted(ruleset.asns()):
        networks.extend(lock.asns.get(asn, ()))

    imports = {name for rule in ruleset.rules if rule.match.ips for name in rule.match.ips.imports}

    for name in sorted(imports):
        if name in lock.imports:
            networks.extend(lock.imports[name].ranges)

    return collapse(networks)


class _Coverage:
    """Counts how many addresses of a network fall inside disjoint, collapsed networks."""

    def __init__(self, networks: list[Network]) -> None:
        self._spans: dict[int, list[tuple[int, int]]] = {4: [], 6: []}

        for network in networks:
            self._spans[network.version].append(
                (int(network.network_address), int(network.broadcast_address))
            )

        for spans in self._spans.values():
            spans.sort()

        self._starts = {
            version: [start for start, _ in spans] for version, spans in self._spans.items()
        }

    def addresses(self, network: Network) -> int:
        low, high = int(network.network_address), int(network.broadcast_address)
        spans = self._spans[network.version]
        index = max(bisect.bisect_right(self._starts[network.version], low) - 1, 0)
        total = 0

        while index < len(spans) and spans[index][0] <= high:
            start, end = spans[index]

            if end >= low:
                total += min(end, high) - max(start, low) + 1

            index += 1

        return total
