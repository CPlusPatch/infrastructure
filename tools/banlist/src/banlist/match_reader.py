"""Reads a rule's match and unless tables, and the list files they reference."""

from collections.abc import Callable
from pathlib import Path, PurePath
from typing import TypeIs

from banlist.listfile import parse_asn, parse_ip, parse_path, read_list_file
from banlist.model import INLINE, Entry, HeaderMatch, IpMatch, ListFile, Match
from banlist.validate import Problems, as_list, as_table, is_int, unknown_keys

RULES_FILE = "rules.toml"


def _is_asn(item: object) -> TypeIs[int]:
    return is_int(item) and 0 < item < 2**32


def _is_name(item: object) -> TypeIs[str]:
    return isinstance(item, str)


class MatchReader:
    """Collects problems in rules.toml and its list files while reading them."""

    def __init__(self, directory: Path) -> None:
        self.directory = directory
        self.path = directory / RULES_FILE
        self.problems = Problems()
        self.line_problems = Problems()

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

    def _list_match[T](
        self, value: object, parse: Callable[[str], T], where: str
    ) -> ListFile[T] | None:
        if value is None:
            return None

        items = as_list(value)

        if items is not None:
            return self._inline_list(items, parse, where)

        table = as_table(value)

        if table is None:
            self._error(where, "must be a list or a table with file")

            return None

        self._reject_unknown(table, {"file"}, where)

        return self._list_file(table.get("file"), parse, where)

    def _inline_list[T](
        self, items: list[object], parse: Callable[[str], T], where: str
    ) -> ListFile[T] | None:
        entries: list[Entry[T]] = []

        for item in items:
            if not isinstance(item, str) or not item:
                self._error(where, "entries must be non-empty strings")

                return None

            try:
                entries.append(Entry(parse(item), self.path, INLINE))
            except ValueError as error:
                self._error(where, str(error))

        return ListFile(self.path, tuple(entries))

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
