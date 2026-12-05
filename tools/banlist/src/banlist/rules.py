"""Loads and validates rules.toml and the list files it references."""

import re
import tomllib
from dataclasses import dataclass
from pathlib import Path
from typing import TypeIs

from banlist.match_reader import RULES_FILE, MatchReader
from banlist.model import Action, Fallback, Import, Rule, Ruleset, is_action, is_fallback
from banlist.sources.prefixes import FORMATS
from banlist.validate import DataError, Problem, as_list, as_table, is_int

__all__ = ["RULES_FILE", "LoadResult", "RulesError", "load_rules", "load_rules_partial"]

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


class _Loader(MatchReader):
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
            # Kept on an allow rule so switching its action back to a block needs no other edit
            robots=bool(robots) and action != "allow",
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
