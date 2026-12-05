from pathlib import Path

import pytest

from banlist.model import Origin
from banlist.ranges import parse_network
from banlist.sources import SourceError, peeringdb
from banlist.sources.ip2asn import load_table, networks_of, origins, parse_table

SOURCES = Path(__file__).parent / "fixtures" / "sources"


def test_counts_only_the_addresses_inside_the_network() -> None:
    table = load_table(SOURCES / "ip2asn-v4.tsv")

    found = origins(table, parse_network("1.2.3.0/25"))

    assert found == {Origin(64500, "US", "Example Hosting Inc."): 128}


def test_counts_each_origin_of_a_network_and_skips_as_zero() -> None:
    table = load_table(SOURCES / "ip2asn-v4.tsv")

    found = origins(table, parse_network("1.2.3.0/24"))

    assert found == {
        Origin(64500, "US", "Example Hosting Inc."): 128,
        Origin(64501, "DE", "OTHER-NET Other Co"): 32,
    }


def test_a_network_inside_one_route_has_one_origin() -> None:
    table = load_table(SOURCES / "ip2asn-v4.tsv")

    found = origins(table, parse_network("66.249.64.0/27"))

    assert found == {Origin(15169, "US", "GOOGLE"): 32}


def test_a_network_in_unrouted_space_has_no_origin() -> None:
    table = load_table(SOURCES / "ip2asn-v4.tsv")

    assert not origins(table, parse_network("203.0.113.7/32"))
    assert not origins(table, parse_network("1.2.3.200/29"))


def test_reads_ipv6_routes() -> None:
    table = load_table(SOURCES / "ip2asn-v6.tsv")

    found = origins(table, parse_network("2001:db8::/32"))

    assert {origin.asn: count for origin, count in found.items()} == {64496: 2**95, 64497: 2**95}


def test_rejects_a_malformed_table_line(tmp_path: Path) -> None:
    path = tmp_path / "ip2asn-v4.tsv"
    path.write_text("1.2.3.0\t1.2.3.255\n", encoding="utf-8")

    with pytest.raises(SourceError, match=r"ip2asn-v4\.tsv:1: invalid line"):
        load_table(path)


def test_reads_peeringdb_types() -> None:
    types = peeringdb.load(SOURCES / "peeringdb.json")

    assert types[15169] == "Content"
    assert types[64501] == "NSP"


def test_skips_peeringdb_rows_without_a_type(tmp_path: Path) -> None:
    path = tmp_path / "peeringdb.json"
    path.write_text('{"data": [{"asn": 1, "info_type": null}, {"asn": 2}]}', encoding="utf-8")

    assert peeringdb.load(path) == {}


@pytest.mark.parametrize("text", ["{", "[]", '{"data": 5}'])
def test_rejects_invalid_peeringdb_content(tmp_path: Path, text: str) -> None:
    path = tmp_path / "peeringdb.json"
    path.write_text(text, encoding="utf-8")

    with pytest.raises(SourceError, match=r"peeringdb\.json"):
        peeringdb.load(path)


def test_rejects_a_table_that_is_not_utf8() -> None:
    with pytest.raises(SourceError, match="ip2asn-v4: not valid UTF-8"):
        parse_table(b"\xff\xfe", "ip2asn-v4")


def test_lists_the_networks_of_an_as_collapsed_and_sorted() -> None:
    table = parse_table(
        b"1.2.3.0\t1.2.3.127\t7\tUS\tA\n1.2.3.128\t1.2.4.255\t7\tUS\tA\n"
        b"1.2.5.0\t1.2.5.255\t8\tUS\tB\n0.0.0.0\t0.0.0.0\t7\tUS\tA\n",
        "ip2asn-v4",
    )

    found = networks_of(table, 4, 7)

    assert [str(network) for network in found] == ["0.0.0.0/32", "1.2.3.0/24", "1.2.4.0/24"]


def test_lists_the_ipv6_networks_of_an_as() -> None:
    table = load_table(SOURCES / "ip2asn-v6.tsv")

    found = networks_of(table, 6, 64496)

    assert found == [parse_network("2001:db8::/33")]


def test_an_as_without_routes_has_no_networks() -> None:
    table = load_table(SOURCES / "ip2asn-v4.tsv")

    assert networks_of(table, 4, 65001) == []
