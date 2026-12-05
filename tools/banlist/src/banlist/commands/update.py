"""banlist update: tags every listed range and rewrites the lock file."""

from dataclasses import replace
from pathlib import Path

from banlist.classify import tag
from banlist.classify.asns import load_asns
from banlist.classify.text import format_tag
from banlist.commands.errors import report_errors
from banlist.lock import LOCK_FILE, read_lock, write_lock
from banlist.model import Lock, Network, RangeInfo
from banlist.ranges import sort_key
from banlist.rules import load_rules
from banlist.sources.cache import Fetch
from banlist.sources.cache import fetch as cached_fetch
from banlist.sources.load import load_sources


def run(directory: Path, fetch: Fetch = cached_fetch) -> int:
    def action() -> int:
        print("\n".join(update(directory, fetch)))

        return 0

    return report_errors(action)


def update(directory: Path, fetch: Fetch) -> list[str]:
    """Write the lock file and return the lines to print."""
    ruleset = load_rules(directory)
    curated = load_asns(directory)
    lock_path = directory / LOCK_FILE
    old = read_lock(lock_path) if lock_path.exists() else Lock({}, {}, {}, {})
    sources = load_sources(fetch)
    listed = list(
        dict.fromkeys(entry.value for file in ruleset.ip_files() for entry in file.entries)
    )
    ranges = {
        network: tag(sources.origins(network), sources.peeringdb, curated) for network in listed
    }

    write_lock(lock_path, replace(old, sources=sources.locked, ranges=ranges))

    changes = _changes(old.ranges, ranges)
    lines = [f"{network}: {before} -> {after}" for network, before, after in changes]
    lines.append(f"{len(ranges)} ranges, {len(changes)} changed")

    return lines


def _changes(
    old: dict[Network, RangeInfo | None], new: dict[Network, RangeInfo | None]
) -> list[tuple[Network, str, str]]:
    changes = [
        (network, "new" if network not in old else format_tag(old[network]), format_tag(info))
        for network, info in new.items()
        if network not in old or old[network] != info
    ]
    changes.extend(
        (network, format_tag(info), "removed")
        for network, info in old.items()
        if network not in new
    )

    return sorted(changes, key=lambda change: sort_key(change[0]))
