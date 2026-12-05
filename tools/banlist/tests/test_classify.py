from collections import Counter
from dataclasses import replace

import pytest

from banlist.classify import tag
from banlist.classify.asns import Curated
from banlist.classify.kind import kind
from banlist.classify.owner import owner
from banlist.classify.text import format_tag
from banlist.model import Origin, RangeInfo, Service


def origin(name: str, asn: int = 64500) -> Origin:
    return Origin(asn, "US", name)


@pytest.mark.parametrize(
    ("name", "expected"),
    [
        ("Example Hosting Inc.", "Example Hosting Inc"),
        ("Amazon.com, Inc.", "Amazon.com, Inc"),
        ("AMAZON-02 Amazon.com, Inc.", "Amazon.com, Inc"),
        ("HETZNER-AS-1 Hetzner  Online", "Hetzner Online"),
        ("GOOGLE", "GOOGLE"),
        ("CHINANET-SH - No.31,Jin-Rong Street", "CHINANET-SH"),
        ("CHINANET-BJ - Beijing", "CHINANET-BJ"),
        ("EXAMPLE-NET - Example Networks Ltd", "Example Networks Ltd"),
    ],
)
def test_owner(name: str, expected: str) -> None:
    assert owner(name) == expected


def test_curated_kind_beats_the_name() -> None:
    curated = {64500: Curated("isp")}

    assert kind(origin("IDC Mobile Hosting"), {64500: "NSP"}, curated) == "isp"


def test_idc_beats_mobile_and_hosting() -> None:
    assert kind(origin("Mobile IDC Hosting"), {}, {}) == "hosting"


def test_mobile_beats_hosting() -> None:
    assert kind(origin("Mobile Server Farm"), {}, {}) == "mobile"


def test_hosting_name_beats_peeringdb() -> None:
    assert kind(origin("Example VPS"), {64500: "NSP"}, {}) == "hosting"


def test_peeringdb_type_is_mapped() -> None:
    assert kind(origin("Example"), {64500: "Educational/Research"}, {}) == "education"


def test_kind_is_unknown_without_any_hint() -> None:
    assert kind(origin("Example"), {64500: "Something New"}, {}) == "unknown"


def test_tag_is_none_for_nothing_routed() -> None:
    assert tag(Counter(), {}, {}) is None


def test_tag_takes_the_origin_with_most_addresses_and_counts_the_others() -> None:
    found = Counter({origin("Small", 1): 10, origin("Large", 2): 200, origin("Mid", 3): 50})

    info = tag(found, {}, {})

    assert info == RangeInfo(2, "Large", "US", "unknown", 2)


def test_curated_name_replaces_the_owner() -> None:
    found = Counter({origin("CHINANET-SH - No.31 Road", 17621): 5})

    info = tag(found, {}, {17621: Curated("isp", "China Unicom Shanghai")})

    assert info == RangeInfo(17621, "China Unicom Shanghai", "US", "isp", 0)


def test_owner_is_kept_when_the_curated_entry_has_no_name() -> None:
    found = Counter({origin("Example", 17621): 5})

    info = tag(found, {}, {17621: Curated("isp")})

    assert info is not None
    assert info.owner == "Example"


def test_format_tag() -> None:
    assert format_tag(None) == "not routed"
    assert format_tag(RangeInfo(16509, "Amazon.com, Inc", "US", "cloud", 0)) == (
        "AS16509, Amazon.com, Inc, US, cloud"
    )
    assert format_tag(RangeInfo(16509, "Amazon.com, Inc", "US", "cloud", 1)) == (
        "AS16509, Amazon.com, Inc, US, cloud (and 1 more)"
    )


def test_format_tag_with_a_service() -> None:
    base = RangeInfo(16509, "Amazon.com, Inc", "US", "cloud", 0)

    assert format_tag(replace(base, service=Service("EC2", "us-east-1", 3))) == (
        "AS16509, Amazon.com, Inc, US, cloud, EC2 us-east-1 (and 3 more)"
    )
    assert format_tag(replace(base, service=Service("AzureFrontDoor", None, 0))) == (
        "AS16509, Amazon.com, Inc, US, cloud, AzureFrontDoor"
    )
    assert format_tag(replace(base, others=1, service=Service("EC2", "us-east-1", 0))) == (
        "AS16509, Amazon.com, Inc, US, cloud (and 1 more), EC2 us-east-1"
    )


def test_tag_keeps_the_service() -> None:
    found = Counter({Origin(1, "US", "Example"): 10})

    info = tag(found, {}, {}, Service("EC2", None, 0))

    assert info is not None
    assert info.service == Service("EC2", None, 0)
    assert tag(Counter(), {}, {}, Service("EC2", None, 0)) is None
