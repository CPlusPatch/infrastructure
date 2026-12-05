"""banlist collapse: merges adjacent listed ranges that have the same tag."""

import re
from collections import defaultdict
from dataclasses import dataclass
from pathlib import Path

from banlist.atomic import write_atomic
from banlist.commands.errors import report_errors
from banlist.lock import LOCK_FILE, read_lock, write_lock
from banlist.model import Entry, ListFile, Lock, Network, RangeInfo, Service
from banlist.ranges import collapse, sort_key
from banlist.rules import load_rules

_TRAILING_COMMENT = re.compile(r"\s+#.*$")


@dataclass(frozen=True)
class Merge:
    network: Network
    parts: tuple[Entry[Network], ...]
    info: RangeInfo


def run(directory: Path) -> int:
    def action() -> int:
        ruleset = load_rules(directory)
        lock_path = directory / LOCK_FILE
        lock = read_lock(lock_path)
        per_file = [(file, _merges(file, lock)) for file in ruleset.ip_files()]
        merges = [merge for _, found in per_file for merge in found]

        if not merges:
            print("nothing to merge")

            return 0

        listed: list[Network] = []

        for file, found in per_file:
            if found:
                text = file.path.read_bytes().decode("utf-8")
                write_atomic(file.path, _rewrite(text, found).encode("utf-8"))

            listed.extend(_listed_after(file, found))

        merged = {merge.network: merge.info for merge in merges}
        ranges = {
            network: merged[network] if network in merged else lock.ranges[network]
            for network in dict.fromkeys(listed)
            if network in merged or network in lock.ranges
        }
        write_lock(lock_path, Lock(lock.sources, ranges, lock.asns, lock.imports))

        for merge in merges:
            parts = ", ".join(str(part.value) for part in _sorted_parts(merge))
            print(f"{merge.network} <- {parts}")

        lines = sum(len(merge.parts) for merge in merges)
        print(f"{lines} lines merged, {lines - len(merges)} removed")

        return 0

    return report_errors(action)


def _merges(file: ListFile[Network], lock: Lock) -> list[Merge]:
    """The merges within each group of entries that share a tag and service.

    Untagged entries never merge.
    """
    groups: defaultdict[
        tuple[int, int, str, str, str, str | None, str | None],
        list[tuple[Entry[Network], RangeInfo]],
    ] = defaultdict(list)

    for entry in file.entries:
        info = lock.ranges.get(entry.value)

        if info is not None:
            service = info.service
            key = (
                entry.value.version,
                info.asn,
                info.owner,
                info.country,
                info.kind,
                service.name if service else None,
                service.region if service else None,
            )
            groups[key].append((entry, info))

    merges: list[Merge] = []

    for members in groups.values():
        values = {entry.value for entry, _ in members}

        for network in collapse(entry.value for entry, _ in members):
            inside = [(entry, info) for entry, info in members if _contains(network, entry.value)]

            if network in values and len(inside) == 1:
                continue

            tag = inside[0][1]
            others = max(info.others for _, info in inside)
            service = (
                Service(
                    tag.service.name,
                    tag.service.region,
                    max(info.service.others for _, info in inside if info.service),
                )
                if tag.service
                else None
            )
            merges.append(
                Merge(
                    network,
                    tuple(entry for entry, _ in inside),
                    RangeInfo(tag.asn, tag.owner, tag.country, tag.kind, others, service),
                )
            )

    return sorted(merges, key=lambda merge: sort_key(merge.network))


def _contains(outer: Network, inner: Network) -> bool:
    return int(outer.network_address) <= int(inner.network_address) and int(
        inner.broadcast_address
    ) <= int(outer.broadcast_address)


def _sorted_parts(merge: Merge) -> list[Entry[Network]]:
    return sorted(merge.parts, key=lambda part: sort_key(part.value))


def _rewrite(text: str, merges: list[Merge]) -> str:
    replaced: dict[int, Network] = {}
    deleted: set[int] = set()

    for merge in merges:
        first, *rest = sorted(merge.parts, key=lambda part: part.line)
        replaced[first.line] = merge.network
        deleted.update(part.line for part in rest)

    lines: list[str] = []

    for number, raw in enumerate(text.split("\n"), start=1):
        if number in deleted:
            continue

        lines.append(_replace(raw, replaced[number]) if number in replaced else raw)

    return "\n".join(lines)


def _replace(raw: str, network: Network) -> str:
    """The line with its entry replaced; the indent, trailing comment and CR stay."""
    body = raw.removesuffix("\r")
    ending = raw[len(body) :]
    comment = _TRAILING_COMMENT.search(body)
    head = body[: comment.start()] if comment else body
    indent = head[: len(head) - len(head.lstrip())]

    return f"{indent}{network}{comment.group() if comment else ''}{ending}"


def _listed_after(file: ListFile[Network], merges: list[Merge]) -> list[Network]:
    """The file's entries in line order once the merges are applied."""
    first = {min(part.line for part in merge.parts): merge.network for merge in merges}
    dropped = {part.line for merge in merges for part in merge.parts} - first.keys()

    return [
        first.get(entry.line, entry.value) for entry in file.entries if entry.line not in dropped
    ]
