"""banlist update: tags every listed range and rewrites the lock file."""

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
from banlist.sources.load import load_import, load_sources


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
        network: tag(
            sources.origins(network), sources.peeringdb, curated, sources.services.lookup(network)
        )
        for network in listed
    }
    asns = {asn: sources.asn_networks(asn) for asn in sorted(ruleset.asns())}
    imports = {source.name: load_import(fetch, source) for source in ruleset.imports}

    write_lock(lock_path, Lock(sources.locked, ranges, asns, imports))

    changes = _changes(old.ranges, ranges)
    lines = [f"{network}: {before} -> {after}" for network, before, after in changes]
    lines.extend(
        _set_changes(
            {f"AS{asn}": found for asn, found in old.asns.items()},
            {f"AS{asn}": found for asn, found in asns.items()},
        )
    )
    lines.extend(
        _set_changes(
            {f"import {name}": item.ranges for name, item in old.imports.items()},
            {f"import {name}": item.ranges for name, item in imports.items()},
        )
    )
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


def _set_changes(
    old: dict[str, tuple[Network, ...]], new: dict[str, tuple[Network, ...]]
) -> list[str]:
    lines = [
        f"{label}: new, {len(found)} ranges"
        if label not in old
        else f"{label}: {len(old[label])} -> {len(found)} ranges"
        for label, found in new.items()
        if old.get(label) != found
    ]
    lines.extend(f"{label}: removed" for label in old if label not in new)

    return lines
