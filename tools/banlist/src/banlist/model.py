"""Types shared by the rules and the lock file."""

from dataclasses import dataclass
from ipaddress import IPv4Network, IPv6Network
from pathlib import Path
from typing import Literal, TypeIs, get_args

type Network = IPv4Network | IPv6Network

Action = Literal["firewall-drop", "silent-drop", "not-found", "allow"]
Fallback = Literal["abort", "silent-drop", "not-found"]
Kind = Literal[
    "cloud",
    "company",
    "crawler",
    "hosting",
    "isp",
    "mobile",
    "transit",
    "content",
    "enterprise",
    "education",
    "government",
    "non-profit",
    "services",
    "unknown",
]

ACTIONS: tuple[str, ...] = get_args(Action)
FALLBACKS: tuple[str, ...] = get_args(Fallback)
KINDS: tuple[str, ...] = get_args(Kind)


def is_action(value: str) -> TypeIs[Action]:
    return value in ACTIONS


def is_fallback(value: str) -> TypeIs[Fallback]:
    return value in FALLBACKS


def is_kind(value: str) -> TypeIs[Kind]:
    return value in KINDS


INLINE = 0
"""The line of an entry written as a list in rules.toml instead of in a list file."""


@dataclass(frozen=True)
class Entry[T]:
    """One line of a list file, or an item of an inline list."""

    value: T
    source: Path
    line: int


@dataclass(frozen=True)
class ListFile[T]:
    """A list file's entries, or an inline list's, whose path is then rules.toml."""

    path: Path
    entries: tuple[Entry[T], ...]


@dataclass(frozen=True)
class IpMatch:
    file: ListFile[Network] | None
    asns: tuple[int, ...]
    imports: tuple[str, ...]


@dataclass(frozen=True)
class HeaderMatch:
    name: str
    value: str


@dataclass(frozen=True)
class Match:
    ips: IpMatch | None
    paths: ListFile[str] | None
    agents: ListFile[str] | None
    headers: tuple[HeaderMatch, ...] | None


@dataclass(frozen=True)
class Rule:
    name: str
    action: Action
    ports: tuple[int, ...]
    match: Match
    unless_headers: tuple[HeaderMatch, ...]
    robots: bool
    targets: tuple[str, ...]
    fallback: Fallback | None
    enabled: bool = True


@dataclass(frozen=True)
class Import:
    name: str
    url: str
    format: str


@dataclass(frozen=True)
class Ruleset:
    rules: tuple[Rule, ...]
    imports: tuple[Import, ...]

    def ip_files(self) -> list[ListFile[Network]]:
        files = (rule.match.ips.file for rule in self.rules if rule.match.ips)

        return list({file.path: file for file in files if file}.values())

    def asns(self) -> set[int]:
        return {asn for rule in self.rules if rule.match.ips for asn in rule.match.ips.asns}

    # By value, not path: inline lists all share rules.toml as their path
    def path_files(self) -> list[ListFile[str]]:
        return list(dict.fromkeys(rule.match.paths for rule in self.rules if rule.match.paths))

    def agent_files(self) -> list[ListFile[str]]:
        return list(dict.fromkeys(rule.match.agents for rule in self.rules if rule.match.agents))


@dataclass(frozen=True)
class Source:
    fetched: str
    sha256: str


@dataclass(frozen=True)
class Origin:
    """An AS as the ip2asn table names it."""

    asn: int
    country: str
    name: str


@dataclass(frozen=True)
class Service:
    """The cloud service and region a range belongs to, and how many other pairs overlap it."""

    name: str
    region: str | None
    others: int


@dataclass(frozen=True)
class Published:
    """A range a cloud provider publishes. A generic service covers the provider's whole cloud."""

    network: Network
    service: str
    region: str | None
    generic: bool


@dataclass(frozen=True)
class RangeInfo:
    asn: int
    owner: str
    country: str
    kind: Kind
    others: int
    service: Service | None = None


@dataclass(frozen=True)
class ImportLock:
    fetched: str
    sha256: str
    ranges: tuple[Network, ...]


@dataclass(frozen=True)
class Lock:
    sources: dict[str, Source]
    # None means the range isn't routed
    ranges: dict[Network, RangeInfo | None]
    asns: dict[int, tuple[Network, ...]]
    imports: dict[str, ImportLock]
