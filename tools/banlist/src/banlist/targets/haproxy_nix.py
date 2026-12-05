"""The haproxy-nix target: pattern files for the ACLs that Nix writes."""

import re
from collections.abc import Iterable

from banlist.targets.base import MATCH_KINDS, Options, Selected, Target


def pattern_files(selected: list[Selected], _options: Options) -> dict[str, str]:
    files: dict[str, str] = {}

    for item in selected:
        rule = item.rule
        match = rule.match

        if match.paths:
            patterns = (_path_regex(entry.value) for entry in match.paths.entries)
            files[f"{rule.name}.paths"] = _lines(patterns)

        if match.agents:
            files[f"{rule.name}.agents"] = _lines(entry.value for entry in match.agents.entries)

        if match.ips:
            files[f"{rule.name}.ips"] = _lines(str(network) for network in item.networks)

    return files


def glob_regex(glob: str) -> str:
    """The regex body for a glob where * matches anything, without anchors."""
    return ".*".join(re.escape(piece) for piece in glob.split("*"))


def _path_regex(glob: str) -> str:
    return f"^{glob_regex(glob)}$"


def _lines(values: Iterable[str]) -> str:
    return "".join(f"{value}\n" for value in values)


HAPROXY_NIX = Target(
    name="haproxy-nix",
    supported=frozenset(
        (kind, action) for kind in MATCH_KINDS for action in ("silent-drop", "not-found", "allow")
    ),
    skipped=frozenset({"firewall-drop"}),
    render=pattern_files,
)
