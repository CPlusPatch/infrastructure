"""The ranges AWS, Google Cloud and Azure publish, with the service and region of each."""

import json
import re
from functools import partial

from banlist.model import Published, Source
from banlist.ranges import parse_network
from banlist.sources import SourceError, decode
from banlist.sources.cache import Fetch
from banlist.validate import as_list, as_table

AWS = ("aws-ip-ranges", "https://ip-ranges.amazonaws.com/ip-ranges.json")
GCP = ("gcp-cloud", "https://www.gstatic.com/ipranges/cloud.json")
AZURE_PAGE = (
    "azure-download-page",
    "https://www.microsoft.com/en-us/download/details.aspx?id=56519",
)
AZURE_NAME = "azure-service-tags"

_AZURE_LINK = re.compile(r'https://download\.microsoft\.com/[^"]*ServiceTags_Public_\d+\.json')


def load(fetch: Fetch) -> tuple[list[Published], dict[str, Source]]:
    """Every published range in provider order, and the data files for the lock."""
    published: list[Published] = []
    locked: dict[str, Source] = {}

    for (name, url), parse in ((AWS, parse_aws), (GCP, parse_gcp)):
        fetched = fetch(name, url, partial(parse, name=name))
        published.extend(parse(fetched.path.read_bytes(), name))
        locked[name] = Source(fetched.fetched, fetched.sha256)

    page_name, page_url = AZURE_PAGE
    page = fetch(page_name, page_url, partial(azure_url, name=page_name))
    url = azure_url(page.path.read_bytes(), page_name)
    fetched = fetch(AZURE_NAME, url, partial(parse_azure, name=AZURE_NAME))
    published.extend(parse_azure(fetched.path.read_bytes(), AZURE_NAME))
    locked[AZURE_NAME] = Source(fetched.fetched, fetched.sha256)

    return published, locked


def azure_url(data: bytes, name: str) -> str:
    """The link to the current service tags file on the download page."""
    match = _AZURE_LINK.search(decode(data, name))

    if match is None:
        msg = f"{name}: no ServiceTags_Public link found"
        raise SourceError(msg)

    return match.group()


def parse_aws(data: bytes, name: str) -> tuple[Published, ...]:
    table = _table(data, name)
    published: list[Published] = []

    for key, field in (("prefixes", "ip_prefix"), ("ipv6_prefixes", "ipv6_prefix")):
        for index, row in enumerate(_rows(table, key, name), start=1):
            where = f"{key} {index}"
            item = as_table(row) or {}
            service = _text(item.get("service"), f"{name}: {where}: service")
            region = _text(item.get("region"), f"{name}: {where}: region")
            published.append(
                _published(item.get(field), service, region, service == "AMAZON", name, where)
            )

    return _nonempty(published, name)


def parse_gcp(data: bytes, name: str) -> tuple[Published, ...]:
    table = _table(data, name)
    published: list[Published] = []

    for index, row in enumerate(_rows(table, "prefixes", name), start=1):
        where = f"prefixes {index}"
        item = as_table(row) or {}
        values = [item[key] for key in ("ipv4Prefix", "ipv6Prefix") if key in item]

        if len(values) != 1:
            msg = f"{name}: {where}: needs one ipv4Prefix or ipv6Prefix"
            raise SourceError(msg)

        service = _text(item.get("service"), f"{name}: {where}: service")
        region = _text(item.get("scope"), f"{name}: {where}: scope")
        published.append(_published(values[0], service, region, False, name, where))

    return _nonempty(published, name)


def parse_azure(data: bytes, name: str) -> tuple[Published, ...]:
    table = _table(data, name)
    published: list[Published] = []

    for index, row in enumerate(_rows(table, "values", name), start=1):
        where = f"values {index}"
        item = as_table(row) or {}
        properties = as_table(item.get("properties"))
        tag = item.get("name")

        if properties is None or not isinstance(tag, str):
            msg = f"{name}: {where}: needs a name and properties"
            raise SourceError(msg)

        region = _text(properties.get("region"), f"{name}: {where}: region", empty=True)
        system = _text(properties.get("systemService"), f"{name}: {where}: systemService", True)
        service = system or tag.split(".", 1)[0]
        prefixes = as_list(properties.get("addressPrefixes"))

        if prefixes is None:
            msg = f"{name}: {where}: addressPrefixes must be a list"
            raise SourceError(msg)

        published.extend(
            _published(prefix, service, region, service == "AzureCloud", name, where)
            for prefix in prefixes
        )

    return _nonempty(published, name)


def _table(data: bytes, name: str) -> dict[str, object]:
    try:
        raw: object = json.loads(decode(data, name))
    except json.JSONDecodeError as error:
        msg = f"{name}: invalid JSON: {error.msg}"
        raise SourceError(msg) from error

    table = as_table(raw)

    if table is None:
        msg = f"{name}: expected a JSON object"
        raise SourceError(msg)

    return table


def _rows(table: dict[str, object], key: str, name: str) -> list[object]:
    rows = as_list(table.get(key))

    if rows is None:
        msg = f"{name}: expected a {key} list"
        raise SourceError(msg)

    return rows


def _text(value: object, where: str, empty: bool = False) -> str:
    """A string; an empty one is an error unless allowed."""
    if not isinstance(value, str) or not (value or empty):
        msg = f"{where} must be {'a' if empty else 'a non-empty'} string"
        raise SourceError(msg)

    return value


def _published(
    prefix: object, service: str, region: str, generic: bool, name: str, where: str
) -> Published:
    if not isinstance(prefix, str):
        msg = f"{name}: {where}: the prefix must be a string"
        raise SourceError(msg)

    try:
        network = parse_network(prefix)
    except ValueError as error:
        msg = f"{name}: {where}: invalid network: {error}"
        raise SourceError(msg) from error

    return Published(network, service, region or None, generic)


def _nonempty(published: list[Published], name: str) -> tuple[Published, ...]:
    if not published:
        msg = f"{name}: no prefixes"
        raise SourceError(msg)

    return tuple(published)
