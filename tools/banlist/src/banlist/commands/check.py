"""banlist check: validates the data directory without touching the network."""

import sys
from collections import defaultdict
from collections.abc import Callable, Hashable
from pathlib import Path

from banlist.classify.asns import load_asns
from banlist.lock import LOCK_FILE, read_lock
from banlist.model import INLINE, Entry, ListFile, Lock, Network, Ruleset
from banlist.ranges import find_overlaps
from banlist.rules import load_rules_partial
from banlist.validate import DataError, Problem


def run(directory: Path) -> int:
    findings = check(directory)

    for finding in findings:
        print(finding.report(), file=sys.stderr)

    return 1 if any(finding.severity == "error" for finding in findings) else 0


def check(directory: Path) -> list[Problem]:
    findings: list[Problem] = []
    loaded = load_rules_partial(directory)
    findings.extend(loaded.problems)
    lock_path = directory / LOCK_FILE
    lock = None

    if lock_path.exists():
        lock = _load(lambda: read_lock(lock_path), findings)
    else:
        findings.append(Problem(lock_path, None, "missing lock file"))

    _load(lambda: load_asns(directory), findings)
    findings.extend(_list_findings(loaded.ruleset))

    if loaded.rules_ok and lock:
        findings.extend(_lock_findings(loaded.ruleset, lock, lock_path))

    return findings


def _load[T](load: Callable[[], T], findings: list[Problem]) -> T | None:
    try:
        return load()
    except DataError as error:
        findings.extend(error.problems)

        return None


def _list_findings(ruleset: Ruleset) -> list[Problem]:
    findings: list[Problem] = []

    for ip_file in ruleset.ip_files():
        findings.extend(_duplicates(ip_file, lambda value: value))
        findings.extend(_overlaps(ip_file))

    for path_file in ruleset.path_files():
        findings.extend(_duplicates(path_file, lambda value: value))

    for agent_file in ruleset.agent_files():
        findings.extend(_duplicates(agent_file, str.casefold))

    return findings


def _duplicates[T](file: ListFile[T], key: Callable[[T], Hashable]) -> list[Problem]:
    groups: defaultdict[Hashable, list[Entry[T]]] = defaultdict(list)

    for entry in file.entries:
        groups[key(entry.value)].append(entry)

    return [
        Problem(
            entry.source,
            entry.line,
            f"duplicate entry {entry.value} (first at line {group[0].line})",
        )
        if entry.line != INLINE
        else Problem(entry.source, None, f"duplicate entry {entry.value} in an inline list")
        for group in groups.values()
        for entry in group[1:]
    ]


def _overlaps(file: ListFile[Network]) -> list[Problem]:
    findings: list[Problem] = []
    networks = [entry.value for entry in file.entries]

    first_entry = {entry.value: entry for entry in reversed(file.entries)}

    for outer, inner in find_overlaps(networks):
        entry = first_entry[inner]
        message = f"{inner} overlaps {outer} (line {first_entry[outer].line})"
        findings.append(Problem(entry.source, entry.line, message))

    return findings


def _lock_findings(ruleset: Ruleset, lock: Lock, lock_path: Path) -> list[Problem]:
    findings: list[Problem] = []
    listed: dict[Network, Entry[Network]] = {}

    for file in ruleset.ip_files():
        for entry in file.entries:
            listed.setdefault(entry.value, entry)

    not_routed = [
        entry
        for network, entry in listed.items()
        if network in lock.ranges and lock.ranges[network] is None
    ]

    for network, entry in listed.items():
        if network not in lock.ranges:
            findings.append(
                Problem(entry.source, entry.line, f"{network} is missing from the lock file")
            )

    if not_routed:
        findings.append(
            Problem(lock_path, None, f"{len(not_routed)} listed ranges are not routed", "warning")
        )
        findings.extend(
            Problem(entry.source, entry.line, f"{entry.value} is not routed", "warning")
            for entry in not_routed
        )

    findings.extend(
        Problem(lock_path, None, f"{network} is not listed in any file", "warning")
        for network in lock.ranges
        if network not in listed
    )

    findings.extend(_reference_findings(ruleset, lock, lock_path))

    return findings


def _reference_findings(ruleset: Ruleset, lock: Lock, lock_path: Path) -> list[Problem]:
    findings: list[Problem] = []
    referenced_asns = ruleset.asns()
    referenced_imports: set[str] = set()

    for rule in ruleset.rules:
        if rule.match.ips is None:
            continue

        referenced_imports.update(rule.match.ips.imports)
        missing = [f"AS{asn}" for asn in rule.match.ips.asns if asn not in lock.asns]
        missing += [
            f'import "{name}"' for name in rule.match.ips.imports if name not in lock.imports
        ]
        findings.extend(
            Problem(
                lock_path,
                None,
                f'rule "{rule.name}": {what} is missing from the lock file, run `banlist update`',
            )
            for what in missing
        )

    findings.extend(
        Problem(lock_path, None, f"AS{asn} is not used by any rule", "warning")
        for asn in lock.asns
        if asn not in referenced_asns
    )
    findings.extend(
        Problem(lock_path, None, f'import "{name}" is not used by any rule', "warning")
        for name in lock.imports
        if name not in referenced_imports
    )

    return findings
