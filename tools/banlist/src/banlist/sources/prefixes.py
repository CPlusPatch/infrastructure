"""The prefixes-json import format published by Google, OpenAI, Bing, Apple and Common Crawl."""

import json
from collections.abc import Callable

from banlist.model import Network
from banlist.ranges import parse_network
from banlist.sources import SourceError, decode
from banlist.validate import as_list, as_table


def parse(data: bytes, name: str) -> tuple[Network, ...]:
    """The networks of the prefixes list; an empty list is an error, not an empty ban."""
    try:
        raw: object = json.loads(decode(data, name))
    except json.JSONDecodeError as error:
        msg = f"{name}: invalid JSON: {error.msg}"
        raise SourceError(msg) from error

    rows = as_list((as_table(raw) or {}).get("prefixes"))

    if rows is None:
        msg = f"{name}: expected an object with a prefixes list"
        raise SourceError(msg)

    networks: list[Network] = []

    for index, row in enumerate(rows, start=1):
        item = as_table(row) or {}
        values = [item[key] for key in ("ipv4Prefix", "ipv6Prefix") if key in item]

        if len(values) != 1 or not isinstance(values[0], str):
            msg = f"{name}: prefix {index} needs one ipv4Prefix or ipv6Prefix string"
            raise SourceError(msg)

        try:
            networks.append(parse_network(values[0]))
        except ValueError as error:
            msg = f"{name}: prefix {index}: invalid network: {error}"
            raise SourceError(msg) from error

    if not networks:
        msg = f"{name}: the prefixes list is empty"
        raise SourceError(msg)

    return tuple(networks)


FORMATS: dict[str, Callable[[bytes, str], tuple[Network, ...]]] = {"prefixes-json": parse}
