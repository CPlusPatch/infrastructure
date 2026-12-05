"""What a render target declares and receives."""

import re
from collections.abc import Callable
from dataclasses import dataclass
from pathlib import Path

from banlist.model import Action, Fallback, Network, Rule

MATCH_KINDS = ("ips", "paths", "agents", "headers", "unless.headers")
HEADER_TOKEN = re.compile(r"[A-Za-z0-9!#$%&'*+.^_`|~-]+")


@dataclass(frozen=True)
class Selected:
    """A rule chosen for a target, with the action the target will enforce."""

    rule: Rule
    action: Action | Fallback
    # Collapsed and sorted; empty when the rule has no ips match
    networks: tuple[Network, ...]


@dataclass(frozen=True)
class Options:
    interface: str = ""
    # Absolute directory the files are written to
    out: Path = Path()


@dataclass(frozen=True)
class Target:
    name: str
    # (match kind, action) pairs; a rule needs every one of its kinds with its action
    supported: frozenset[tuple[str, Action | Fallback]]
    # Actions another layer handles; skipped unless a rule lists this target
    skipped: frozenset[Action]
    # Filename to content
    render: Callable[[list[Selected], Options], dict[str, str]]
    needs_interface: bool = False
    # Messages for input the target can't write safely
    check: Callable[[list[Selected], Options], list[str]] | None = None


def match_kinds(rule: Rule) -> list[str]:
    match = rule.match
    present = {
        "ips": match.ips is not None,
        "paths": match.paths is not None,
        "agents": match.agents is not None,
        "headers": match.headers is not None,
        "unless.headers": bool(rule.unless_headers),
    }

    return [kind for kind in MATCH_KINDS if present[kind]]
