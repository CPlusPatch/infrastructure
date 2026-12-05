"""banlist stats: counts the listed ranges by kind, country and AS."""

from collections import defaultdict
from collections.abc import Callable
from ipaddress import IPv4Network
from pathlib import Path

from banlist.commands.errors import report_errors
from banlist.commands.show import NOT_IN_LOCK, listed_ranges
from banlist.lock import LOCK_FILE, read_lock
from banlist.model import RangeInfo
from banlist.rules import load_rules

NOT_ROUTED = "not routed"


def run(directory: Path, top: int = 10) -> int:
    def action() -> int:
        ruleset = load_rules(directory)
        lock = read_lock(directory / LOCK_FILE)
        rows: list[tuple[int, RangeInfo | None, bool]] = [
            (
                network.num_addresses if isinstance(network, IPv4Network) else 0,
                lock.ranges.get(network),
                network in lock.ranges,
            )
            for network in listed_ranges(ruleset)
        ]
        addresses = sum(size for size, _, _ in rows)

        print(f"{len(rows)} ranges, {addresses} IPv4 addresses")
        _section("kind", rows, lambda info: info.kind, None)
        _section("country", rows, lambda info: info.country, top)
        _section("AS", rows, lambda info: f"AS{info.asn} {info.owner}", top)

        return 0

    return report_errors(action)


def _section(
    title: str,
    rows: list[tuple[int, RangeInfo | None, bool]],
    label: Callable[[RangeInfo], str],
    top: int | None,
) -> None:
    counts: defaultdict[str, list[int]] = defaultdict(lambda: [0, 0])

    for size, info, in_lock in rows:
        name = label(info) if info is not None else NOT_ROUTED if in_lock else NOT_IN_LOCK

        counts[name][0] += 1
        counts[name][1] += size

    ordered = sorted(counts.items(), key=lambda item: (-item[1][0], item[0]))
    shown = ordered if top is None else ordered[:top]

    print(title)

    for name, (ranges, size) in shown:
        print(f"  {ranges:>6}  {size:>12}  {name}")

    if len(shown) < len(ordered):
        print(f"  and {len(ordered) - len(shown)} more")
