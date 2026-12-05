"""Loads and validates rules.toml and the list files it references."""

import re
import tomllib
from collections.abc import Callable
from dataclasses import dataclass
from pathlib import Path, PurePath
from typing import TypeIs

from banlist.listfile import parse_asn, parse_ip, parse_path, read_list_file
from banlist.model import (
    Action,
    Fallback,
    HeaderMatch,
    Import,
    IpMatch,
    ListFile,
    Match,
    Rule,
    Ruleset,
    is_action,
    is_fallback,
)
from banlist.sources.prefixes import FORMATS
from banlist.validate import (
    DataError,
    Problem,
    Problems,
    as_list,
    as_table,
    is_int,
    unknown_keys,
)

RULES_FILE = "rules.toml"
RULE_NAME = re.compile(r"[a-z][a-z0-9-]*")


class RulesError(DataError):
    """Invalid rules.toml or list file content."""


@dataclass(frozen=True)
class LoadResult:
    """What parsed and every problem; rules_ok is false if more than list lines are invalid."""

    ruleset: Ruleset
    problems: list[Problem]
    rules_ok: bool


def load_rules(directory: Path) -> Ruleset:
    result = load_rules_partial(directory)

    if result.problems:
        raise RulesError(result.problems)

    return result.ruleset


def load_rules_partial(directory: Path) -> LoadResult:
    return _Loader(directory).load()


def _is_target(item: object) -> TypeIs[str]:
    return isinstance(item, str) and bool(item)


def _is_asn(item: object) -> TypeIs[int]:
    return is_int(item) and 0 < item < 2**32


def _is_name(item: object) -> TypeIs[str]:
    return isinstance(item, str)


class _Loader:
    def __init__(self, directory: Path) -> None:
        self.directory = directory
        self.path = directory / RULES_FILE
        self.problems = Problems()
        self.line_problems = Problems()

    def load(self) -> LoadResult:
        empty = Ruleset(rules=(), imports=())

        try:
            raw = tomllib.loads(self.path.read_text(encoding="utf-8"))
        except OSError as error:
            self.problems.add(self.path, f"cannot read file: {error.strerror}")

            return LoadResult(empty, self.problems.unique(), rules_ok=False)
        except UnicodeDecodeError:
            self.problems.add(self.path, "not valid UTF-8")

            return LoadResult(empty, self.problems.unique(), rules_ok=False)
        except tomllib.TOMLDecodeError as error:
            self.problems.add(self.path, f"invalid TOML: {error}")

            return LoadResult(empty, self.problems.unique(), rules_ok=False)

        table = as_table(raw) or {}
        self._reject_unknown(table, {"rule", "import"}, "top level")

        imports = self._imports(table.get("import"))
        rules = self._rules(table.get("rule"), set(imports))

        ruleset = Ruleset(rules=tuple(rules), imports=tuple(imports.values()))
        problems = [*self.problems.unique(), *self.line_problems.unique()]

        return LoadResult(ruleset, problems, rules_ok=not self.problems)

    def _error(self, where: str, message: str) -> None:
        self.problems.add(self.path, f"{where}: {message}")

    def _reject_unknown(self, table: dict[str, object], allowed: set[str], where: str) -> None:
        for key in unknown_keys(table, allowed):
            self._error(where, f'unknown key "{key}"')

    def _string(self, value: object, where: str, field: str) -> str | None:
        if isinstance(value, str) and value:
            return value

        self._error(where, f"{field} must be a non-empty string")

        return None

    def _imports(self, value: object) -> dict[str, Import]:
        if value is None:
            return {}

        table = as_table(value)

        if table is None:
            self._error("import", "must be a table of tables")

            return {}

        imports: dict[str, Import] = {}

        for name, item in table.items():
            where = f'import "{name}"'
            fields = as_table(item)

            if fields is None:
                self._error(where, "must be a table")
                continue

            self._reject_unknown(fields, {"url", "format"}, where)
            url = self._string(fields.get("url"), where, "url")
            data_format = self._string(fields.get("format"), where, "format")

            if data_format and data_format not in FORMATS:
                known = ", ".join(sorted(FORMATS))
                self._error(where, f'unknown format "{data_format}", known formats: {known}')

            if url and data_format:
                imports[name] = Import(name, url, data_format)

        return imports

    def _rules(self, value: object, import_names: set[str]) -> list[Rule]:
        if value is None:
            return []

        items = as_list(value)

        if items is None:
            self._error("rule", "must be an array of tables")

            return []

        rules: list[Rule] = []
        names: set[str] = set()

        for index, item in enumerate(items, start=1):
            rule = self._rule(item, index, import_names, names)

            if rule:
                rules.append(rule)

        return rules

    def _rule(
        self, item: object, index: int, import_names: set[str], names: set[str]
    ) -> Rule | None:
        fields = as_table(item)
        name = fields.get("name") if fields else None
        where = f'rule "{name}"' if isinstance(name, str) else f"rule #{index}"

        if fields is None:
            self._error(where, "must be a table")

            return None

        before = len(self.problems)
        self._reject_unknown(
            fields,
            {
                "name",
                "action",
                "enabled",
                "ports",
                "robots",
                "targets",
                "fallback",
                "match",
                "unless",
            },
            where,
        )

        rule_name = self._string(name, where, "name")

        if rule_name:
            if not RULE_NAME.fullmatch(rule_name):
                self._error(where, "name must match [a-z][a-z0-9-]*")

            if rule_name in names:
                self._error(where, "name is used by another rule")

            names.add(rule_name)

        action = self._action(fields.get("action"), where)
        ports = self._ports(fields.get("ports"), action, where)
        fallback = self._fallback(fields.get("fallback"), action, where)
        robots = fields.get("robots", False)

        if not isinstance(robots, bool):
            self._error(where, "robots must be true or false")
        elif robots and action == "allow":
            self._error(where, "robots is not allowed with allow")

        enabled = fields.get("enabled", True)

        if not isinstance(enabled, bool):
            self._error(where, "enabled must be true or false")

        targets = self._targets(fields.get("targets"), where)
        match = self._match(fields.get("match"), import_names, where)
        unless_headers = self._unless(fields.get("unless"), where)

        if len(self.problems) > before or not (rule_name and action and match):
            return None

        return Rule(
            name=rule_name,
            action=action,
            ports=ports,
            match=match,
            unless_headers=unless_headers,
            robots=bool(robots),
            targets=targets,
            fallback=fallback,
            enabled=bool(enabled),
        )

    def _action(self, value: object, where: str) -> Action | None:
        if isinstance(value, str) and is_action(value):
            return value

        self._error(where, 'action must be "firewall-drop", "silent-drop", "not-found" or "allow"')

        return None

    def _ports(self, value: object, action: str | None, where: str) -> tuple[int, ...]:
        if value is None:
            if action == "firewall-drop":
                self._error(where, "firewall-drop requires ports")

            return ()

        if action is not None and action != "firewall-drop":
            self._error(where, "ports is only allowed with firewall-drop")

            return ()

        items = as_list(value)

        if not items:
            self._error(where, "ports must be a non-empty list")

            return ()

        ports: list[int] = []

        for port in items:
            if is_int(port) and port in ports:
                self._error(where, f"port {port} is listed twice")
            elif is_int(port) and 1 <= port <= 65535:
                ports.append(port)
            else:
                self._error(where, f"port {port!r} must be an integer from 1 to 65535")

        return tuple(ports)

    def _fallback(self, value: object, action: Action | None, where: str) -> Fallback | None:
        if value is None:
            return None

        if action is not None and action != "firewall-drop":
            self._error(where, "fallback is only allowed with firewall-drop")

            return None

        if isinstance(value, str) and is_fallback(value):
            return value

        self._error(where, 'fallback must be "abort", "silent-drop" or "not-found"')

        return None

    def _targets(self, value: object, where: str) -> tuple[str, ...]:
        return self._list_of(
            value, _is_target, where, "targets must be a list of non-empty strings"
        )

    def _match(self, value: object, import_names: set[str], where: str) -> Match | None:
        table = as_table(value)

        if table is None:
            self._error(where, "match is required and must be a table")

            return None

        self._reject_unknown(table, {"ips", "paths", "agents", "headers"}, f"{where} match")

        if not table:
            self._error(where, "match needs at least one of ips, paths, agents, headers")

        ips = self._ips(table.get("ips"), import_names, where) if "ips" in table else None
        paths = self._list_match(table.get("paths"), parse_path, f"{where} match.paths")
        agents = self._list_match(table.get("agents"), str, f"{where} match.agents")
        headers = self._headers(table.get("headers"), f"{where} match.headers")

        return Match(ips=ips, paths=paths, agents=agents, headers=headers)

    def _ips(self, value: object, import_names: set[str], where: str) -> IpMatch | None:
        here = f"{where} match.ips"
        table = as_table(value)

        if not table:
            self._error(here, "must be a table with file, asns or import")

            return None

        before = len(self.problems)
        self._reject_unknown(table, {"file", "asns", "import"}, here)
        file = self._list_file(table.get("file"), parse_ip, here) if "file" in table else None
        asns = self._asns(table.get("asns"), here)
        imports = self._import_refs(table.get("import"), import_names, here)

        asns_file = as_table(table.get("asns")) is not None

        if len(self.problems) == before and not (file or asns or asns_file or imports):
            self._error(here, "ips match needs a file, asns or import")

        return IpMatch(file=file, asns=asns, imports=imports)

    def _asns(self, value: object, where: str) -> tuple[int, ...]:
        table = as_table(value)

        if table is None:
            message = "asns must be a list of AS numbers or a table with file"

            return self._list_of(value, _is_asn, where, message)

        here = f"{where}.asns"
        self._reject_unknown(table, {"file"}, here)
        file = self._list_file(table.get("file"), parse_asn, here)

        return tuple(entry.value for entry in file.entries) if file else ()

    def _import_refs(self, value: object, import_names: set[str], where: str) -> tuple[str, ...]:
        names = self._list_of(value, _is_name, where, "import must be a list of import names")

        for name in names:
            if name not in import_names:
                self._error(where, f'import "{name}" is not defined under [import.{name}]')

        return names

    def _list_of[T](
        self, value: object, predicate: Callable[[object], TypeIs[T]], where: str, message: str
    ) -> tuple[T, ...]:
        if value is None:
            return ()

        items = as_list(value)
        valid = tuple(item for item in items or [] if predicate(item))

        if items is None or len(valid) != len(items):
            self._error(where, message)

            return ()

        return valid

    def _list_match[T](
        self, value: object, parse: Callable[[str], T], where: str
    ) -> ListFile[T] | None:
        if value is None:
            return None

        table = as_table(value)

        if table is None:
            self._error(where, "must be a table with file")

            return None

        self._reject_unknown(table, {"file"}, where)

        return self._list_file(table.get("file"), parse, where)

    def _list_file[T](
        self, value: object, parse: Callable[[str], T], where: str
    ) -> ListFile[T] | None:
        name = self._string(value, where, "file")

        if name is None:
            return None

        relative = PurePath(name)

        if relative.is_absolute() or ".." in relative.parts:
            self._error(where, f'file "{name}" must stay inside the data directory')

            return None

        path = self.directory / name

        return read_list_file(path, parse, where, self.problems, self.line_problems)

    def _headers(self, value: object, where: str) -> tuple[HeaderMatch, ...] | None:
        if value is None:
            return None

        items = as_list(value)

        if not items:
            self._error(where, "must be a non-empty list of { name, value } tables")

            return None

        headers: list[HeaderMatch] = []

        for item in items:
            fields = as_table(item)

            if fields is None:
                self._error(where, "must be a list of { name, value } tables")
                continue

            self._reject_unknown(fields, {"name", "value"}, where)
            name = self._string(fields.get("name"), where, "name")
            pattern = self._string(fields.get("value"), where, "value")

            if name and pattern:
                headers.append(HeaderMatch(name, pattern))

        return tuple(headers)

    def _unless(self, value: object, where: str) -> tuple[HeaderMatch, ...]:
        if value is None:
            return ()

        table = as_table(value)

        if table is None:
            self._error(where, "unless must be a table")

            return ()

        self._reject_unknown(table, {"headers"}, f"{where} unless")

        return self._headers(table.get("headers"), f"{where} unless.headers") or ()
