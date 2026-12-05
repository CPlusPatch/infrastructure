import hashlib
import json
from collections.abc import Callable
from pathlib import Path

import pytest

from banlist.model import Published
from banlist.ranges import parse_network
from banlist.sources import SourceError, clouds
from banlist.sources.cache import Check, Fetch, Fetched

SOURCES = Path(__file__).parent / "fixtures" / "sources"


def as_bytes(value: object) -> bytes:
    return json.dumps(value).encode("utf-8")


def test_reads_aws_prefixes_of_both_versions() -> None:
    found = clouds.parse_aws((SOURCES / "aws-ip-ranges.json").read_bytes(), "aws")

    assert found[:2] == (
        Published(parse_network("1.2.3.0/25"), "AMAZON", "us-east-1", True),
        Published(parse_network("1.2.3.0/25"), "EC2", "us-east-1", False),
    )
    assert found[-1] == Published(parse_network("2600:1f00::/32"), "EC2", "us-east-1", False)
    assert len(found) == 4


def test_reads_gcp_prefixes_with_their_scope() -> None:
    found = clouds.parse_gcp((SOURCES / "gcp-cloud.json").read_bytes(), "gcp")

    assert found == (
        Published(parse_network("66.249.64.0/24"), "Google Cloud", "us-central1", False),
        Published(parse_network("2600:1900::/35"), "Google Cloud", "us-east1", False),
    )


def test_reads_azure_tags_with_the_service_from_the_name_when_there_is_no_system_service() -> None:
    found = clouds.parse_azure((SOURCES / "azure-service-tags.json").read_bytes(), "azure")

    assert found == (
        Published(parse_network("2001:db8:1::/48"), "AzureCloud", "westeurope", True),
        Published(parse_network("2001:db8:1::/48"), "AzureStorage", "westeurope", False),
        Published(parse_network("2001:db8:2::/64"), "AzureStorage", "westeurope", False),
        Published(parse_network("2001:db8:3::/64"), "AzureFrontDoor", None, False),
    )


def test_azure_tag_without_a_dot_or_region_is_a_generic_service_without_region() -> None:
    data = as_bytes(
        {
            "values": [
                {
                    "name": "AzureCloud",
                    "properties": {
                        "region": "",
                        "systemService": "",
                        "addressPrefixes": ["10.0.0.0/8"],
                    },
                }
            ]
        }
    )

    assert clouds.parse_azure(data, "azure") == (
        Published(parse_network("10.0.0.0/8"), "AzureCloud", None, True),
    )


@pytest.mark.parametrize(
    ("parse", "data", "message"),
    [
        (clouds.parse_aws, b"{", r"^src: invalid JSON"),
        (clouds.parse_aws, b"\xff", r"^src: not valid UTF-8"),
        (clouds.parse_aws, b"[]", r"^src: expected a JSON object"),
        (clouds.parse_aws, b"{}", r"^src: expected a prefixes list"),
        (clouds.parse_aws, b'{"prefixes": [], "ipv6_prefixes": []}', r"^src: no prefixes"),
        (
            clouds.parse_aws,
            b'{"prefixes": [{"ip_prefix": "1.2.3.0/24", "region": "r"}], "ipv6_prefixes": []}',
            r"^src: prefixes 1: service must be a non-empty string",
        ),
        (
            clouds.parse_aws,
            b'{"prefixes": [{"ip_prefix": "x", "region": "r", "service": "S"}],'
            b' "ipv6_prefixes": []}',
            r"^src: prefixes 1: invalid network",
        ),
        (
            clouds.parse_aws,
            b'{"prefixes": [{"ip_prefix": 1, "region": "r", "service": "S"}], "ipv6_prefixes": []}',
            r"^src: prefixes 1: the prefix must be a string",
        ),
        (clouds.parse_gcp, b"{", r"^src: invalid JSON"),
        (clouds.parse_gcp, b'{"prefixes": []}', r"^src: no prefixes"),
        (
            clouds.parse_gcp,
            b'{"prefixes": [{"service": "S", "scope": "r"}]}',
            r"^src: prefixes 1: needs one ipv4Prefix or ipv6Prefix",
        ),
        (
            clouds.parse_gcp,
            b'{"prefixes": [{"ipv4Prefix": "1.2.3.0/24", "service": "S"}]}',
            r"^src: prefixes 1: scope must be a non-empty string",
        ),
        (clouds.parse_azure, b'{"values": []}', r"^src: no prefixes"),
        (clouds.parse_azure, b"{}", r"^src: expected a values list"),
        (clouds.parse_azure, b'{"values": [{"name": "A"}]}', r"^src: values 1: needs a name"),
        (
            clouds.parse_azure,
            b'{"values": [{"name": "A", "properties": {"region": "", "systemService": ""}}]}',
            r"^src: values 1: addressPrefixes must be a list",
        ),
        (
            clouds.parse_azure,
            b'{"values": [{"name": "A", "properties": {"systemService": "",'
            b' "addressPrefixes": []}}]}',
            r"^src: values 1: region must be a string",
        ),
    ],
)
def test_rejects_invalid_cloud_files(
    parse: Callable[[bytes, str], tuple[Published, ...]], data: bytes, message: str
) -> None:
    with pytest.raises(SourceError, match=message):
        parse(data, "src")


def test_finds_the_azure_link_on_the_download_page() -> None:
    page = (SOURCES / "azure-download-page.html").read_bytes()

    assert clouds.azure_url(page, "page") == (
        "https://download.microsoft.com/download/7/1/d/71d86715/ServiceTags_Public_20261130.json"
    )


@pytest.mark.parametrize(
    "page",
    [
        b"<html></html>",
        b'<a href="https://download.microsoft.com/x/ServiceTags_China_20261130.json">',
        b'<a href="https://example.com/ServiceTags_Public_20261130.json">',
    ],
)
def test_a_page_without_the_link_is_an_error(page: bytes) -> None:
    with pytest.raises(SourceError, match=r"^page: no ServiceTags_Public link"):
        clouds.azure_url(page, "page")


def test_load_fetches_the_azure_file_from_the_page_and_locks_only_the_data_files(
    fetch: Fetch,
) -> None:
    urls: dict[str, str] = {}

    def recording(name: str, url: str, check: Check | None = None) -> Fetched:
        urls[name] = url

        return fetch(name, url, check)

    published, locked = clouds.load(recording)

    assert set(locked) == {"aws-ip-ranges", "gcp-cloud", "azure-service-tags"}
    assert (
        locked["gcp-cloud"].sha256
        == hashlib.sha256((SOURCES / "gcp-cloud.json").read_bytes()).hexdigest()
    )
    assert urls["azure-service-tags"].endswith("ServiceTags_Public_20261130.json")
    assert urls["azure-download-page"] == clouds.AZURE_PAGE[1]
    assert len(published) == 10


def test_load_passes_checks_that_reject_bad_downloads(fetch: Fetch) -> None:
    checks: dict[str, Check | None] = {}

    def recording(name: str, url: str, check: Check | None = None) -> Fetched:
        checks[name] = check

        return fetch(name, url, check)

    clouds.load(recording)

    for name in ("aws-ip-ranges", "gcp-cloud", "azure-download-page", "azure-service-tags"):
        check = checks[name]
        assert check is not None

        with pytest.raises(SourceError):
            check(b"{}" if name != "azure-download-page" else b"nothing")
