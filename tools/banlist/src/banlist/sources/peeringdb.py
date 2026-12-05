"""PeeringDB's network types, by AS number."""

import json
from pathlib import Path

from banlist.sources import SourceError, decode
from banlist.validate import as_list, as_table, is_int

NAME = "peeringdb"
URL = "https://www.peeringdb.com/api/net?fields=asn,info_type"


def load(path: Path) -> dict[int, str]:
    return parse(path.read_bytes(), path.name)


def parse(data: bytes, name: str) -> dict[int, str]:
    """AS number to info_type; entries without both are skipped."""
    try:
        raw: object = json.loads(decode(data, name))
    except json.JSONDecodeError as error:
        msg = f"{name}: invalid JSON: {error.msg}"
        raise SourceError(msg) from error

    rows = as_list((as_table(raw) or {}).get("data"))

    if rows is None:
        msg = f"{name}: expected an object with a data list"
        raise SourceError(msg)

    types: dict[int, str] = {}

    for row in rows:
        item = as_table(row) or {}
        asn, info_type = item.get("asn"), item.get("info_type")

        if is_int(asn) and isinstance(info_type, str):
            types[asn] = info_type

    return types
