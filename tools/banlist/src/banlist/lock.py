"""Reads and writes banlist.lock.json."""

import json
import re
from datetime import date
from pathlib import Path

from banlist.atomic import write_atomic
from banlist.model import ImportLock, Lock, Network, RangeInfo, Service, Source, is_kind
from banlist.ranges import parse_network, sort_key
from banlist.validate import DataError, Problems, as_list, as_table, is_int, unknown_keys

LOCK_FILE = "banlist.lock.json"
VERSION = 1

_SHA256 = re.compile(r"[0-9a-f]{64}")


class LockError(DataError):
    """Invalid lock file content."""


def read_lock(path: Path) -> Lock:
    try:
        text = path.read_text(encoding="utf-8")
    except OSError as error:
        problems = Problems()
        problems.add(path, f"cannot read file: {error.strerror}")
        raise LockError(problems.items) from error
    except UnicodeDecodeError as error:
        problems = Problems()
        problems.add(path, "not valid UTF-8")
        raise LockError(problems.items) from error

    return parse_lock(text, path)


def write_lock(path: Path, lock: Lock) -> None:
    write_atomic(path, dump_lock(lock).encode("utf-8"))


def parse_lock(text: str, path: Path) -> Lock:
    try:
        raw: object = json.loads(text)
    except json.JSONDecodeError as error:
        problems = Problems()
        problems.add(path, f"invalid JSON: {error.msg}", error.lineno)
        raise LockError(problems.items) from error

    reader = _Reader(path)
    lock = reader.read(raw)

    if reader.problems or lock is None:
        raise LockError(reader.problems.unique())

    return lock


def dump_lock(lock: Lock) -> str:
    """One line per range, ASN and import, with everything sorted, so diffs stay small."""
    sections = {
        "asns": [
            (str(asn), _dumps(_network_strings(networks)))
            for asn, networks in sorted(lock.asns.items())
        ],
        "imports": [
            (
                name,
                _dumps(
                    {
                        "fetched": item.fetched,
                        "sha256": item.sha256,
                        "ranges": _network_strings(item.ranges),
                    }
                ),
            )
            for name, item in sorted(lock.imports.items())
        ],
        "ranges": [
            (str(network), "null" if info is None else _dumps(_range_fields(info)))
            for network, info in sorted(lock.ranges.items(), key=lambda pair: sort_key(pair[0]))
        ],
        "sources": [
            (name, _dumps({"fetched": source.fetched, "sha256": source.sha256}))
            for name, source in sorted(lock.sources.items())
        ],
    }
    blocks = [f"  {_dumps(name)}: {_block(entries)}" for name, entries in sections.items()]
    blocks.append(f'  "version": {VERSION}')

    return "{\n" + ",\n".join(blocks) + "\n}\n"


def _is_date(text: str) -> bool:
    try:
        return len(text) == 10 and date.fromisoformat(text).isoformat() == text
    except ValueError:
        return False


def _block(entries: list[tuple[str, str]]) -> str:
    if not entries:
        return "{}"

    body = ",\n".join(f"    {_dumps(key)}: {value}" for key, value in entries)

    return "{\n" + body + "\n  }"


def _dumps(value: object) -> str:
    return json.dumps(value, sort_keys=True, ensure_ascii=False)


def _network_strings(networks: tuple[Network, ...]) -> list[str]:
    return [str(network) for network in sorted(networks, key=sort_key)]


def _range_fields(info: RangeInfo) -> dict[str, object]:
    fields: dict[str, object] = {
        "asn": info.asn,
        "owner": info.owner,
        "country": info.country,
        "kind": info.kind,
        "others": info.others,
    }

    if info.service:
        fields["service"] = {
            "name": info.service.name,
            "region": info.service.region,
            "others": info.service.others,
        }

    return fields


class _Reader:
    def __init__(self, path: Path) -> None:
        self.path = path
        self.problems = Problems()

    def read(self, raw: object) -> Lock | None:
        table = as_table(raw)

        if table is None:
            self._error("lock", "must be a JSON object")

            return None

        keys = {"version", "sources", "ranges", "asns", "imports"}

        for key in unknown_keys(table, keys):
            self._error("lock", f'unknown key "{key}"')

        for key in sorted(keys - table.keys()):
            self._error("lock", f'missing key "{key}"')

        if "version" in table and table["version"] != VERSION:
            self._error("version", f"must be {VERSION}")

        return Lock(
            sources=self._sources(table.get("sources", {})),
            ranges=self._ranges(table.get("ranges", {})),
            asns=self._asns(table.get("asns", {})),
            imports=self._imports(table.get("imports", {})),
        )

    def _error(self, where: str, message: str) -> None:
        self.problems.add(self.path, f"{where}: {message}")

    def _entries(self, value: object, where: str) -> dict[str, object]:
        table = as_table(value)

        if table is None:
            self._error(where, "must be an object")

            return {}

        return table

    def _network(self, text: object, where: str) -> Network | None:
        if not isinstance(text, str):
            self._error(where, "network must be a string")

            return None

        try:
            network = parse_network(text)
        except ValueError as error:
            self._error(where, f'invalid network "{text}": {error}')

            return None

        if str(network) != text:
            self._error(where, f'network "{text}" must be written as "{network}"')

            return None

        return network

    def _networks(self, value: object, where: str) -> tuple[Network, ...]:
        items = as_list(value)

        if items is None:
            self._error(where, "must be a list of networks")

            return ()

        networks = (self._network(item, where) for item in items)

        return tuple(network for network in networks if network)

    def _fetched(self, fields: dict[str, object], where: str) -> tuple[str, str]:
        fetched = fields.get("fetched")
        sha256 = fields.get("sha256")

        if not isinstance(fetched, str) or not _is_date(fetched):
            self._error(where, "fetched must be a YYYY-MM-DD date")

        if not isinstance(sha256, str) or not _SHA256.fullmatch(sha256):
            self._error(where, "sha256 must be 64 lowercase hex digits")

        return str(fetched), str(sha256)

    def _sources(self, value: object) -> dict[str, Source]:
        sources: dict[str, Source] = {}

        for name, item in self._entries(value, "sources").items():
            where = f'sources "{name}"'
            fields = as_table(item)

            if fields is None:
                self._error(where, "must be an object")
                continue

            for key in unknown_keys(fields, {"fetched", "sha256"}):
                self._error(where, f'unknown key "{key}"')

            sources[name] = Source(*self._fetched(fields, where))

        return sources

    def _imports(self, value: object) -> dict[str, ImportLock]:
        imports: dict[str, ImportLock] = {}

        for name, item in self._entries(value, "imports").items():
            where = f'imports "{name}"'
            fields = as_table(item)

            if fields is None:
                self._error(where, "must be an object")
                continue

            for key in unknown_keys(fields, {"fetched", "sha256", "ranges"}):
                self._error(where, f'unknown key "{key}"')

            fetched, sha256 = self._fetched(fields, where)
            imports[name] = ImportLock(fetched, sha256, self._networks(fields.get("ranges"), where))

        return imports

    def _asns(self, value: object) -> dict[int, tuple[Network, ...]]:
        asns: dict[int, tuple[Network, ...]] = {}

        for key, item in self._entries(value, "asns").items():
            where = f'asns "{key}"'

            if not key.isascii() or not key.isdigit() or str(int(key)) != key or int(key) == 0:
                self._error(where, "key must be an AS number")
                continue

            asns[int(key)] = self._networks(item, where)

        return asns

    def _ranges(self, value: object) -> dict[Network, RangeInfo | None]:
        ranges: dict[Network, RangeInfo | None] = {}

        for key, item in self._entries(value, "ranges").items():
            where = f'ranges "{key}"'
            network = self._network(key, where)
            info = self._range_info(item, where)

            if network and (info or item is None):
                ranges[network] = info

        return ranges

    def _range_info(self, item: object, where: str) -> RangeInfo | None:
        if item is None:
            return None

        fields = as_table(item)

        if fields is None:
            self._error(where, "must be null or an object")

            return None

        for key in unknown_keys(fields, {"asn", "owner", "country", "kind", "others", "service"}):
            self._error(where, f'unknown key "{key}"')

        asn = fields.get("asn")
        owner = fields.get("owner")
        country = fields.get("country")
        kind = fields.get("kind")
        others = fields.get("others")
        before = len(self.problems)
        service = self._service(fields, where)

        if not is_int(asn) or asn < 0:
            self._error(where, "asn must be a non-negative integer")

        if not isinstance(owner, str):
            self._error(where, "owner must be a string")

        if not isinstance(country, str):
            self._error(where, "country must be a string")

        if not isinstance(kind, str) or not is_kind(kind):
            self._error(where, "kind must be one of the known kinds")

        if not is_int(others) or others < 0:
            self._error(where, "others must be a non-negative integer")

        if len(self.problems) > before or not (
            is_int(asn)
            and isinstance(owner, str)
            and isinstance(country, str)
            and isinstance(kind, str)
            and is_kind(kind)
            and is_int(others)
        ):
            return None

        return RangeInfo(
            asn=asn, owner=owner, country=country, kind=kind, others=others, service=service
        )

    def _service(self, range_fields: dict[str, object], where: str) -> Service | None:
        if "service" not in range_fields:
            return None

        fields = as_table(range_fields["service"])

        if fields is None:
            self._error(where, "service must be an object")

            return None

        for key in unknown_keys(fields, {"name", "region", "others"}):
            self._error(where, f'service: unknown key "{key}"')

        name = fields.get("name")
        region = fields.get("region")
        others = fields.get("others")
        before = len(self.problems)

        if not isinstance(name, str) or not name:
            self._error(where, "service: name must be a non-empty string")

        if region is not None and (not isinstance(region, str) or not region):
            self._error(where, "service: region must be null or a non-empty string")

        if not is_int(others) or others < 0:
            self._error(where, "service: others must be a non-negative integer")

        if len(self.problems) > before or not (isinstance(name, str) and is_int(others)):
            return None

        return Service(name, region if isinstance(region, str) else None, others)
