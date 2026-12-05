import pytest

from banlist.ranges import collapse, find_overlaps, parse_network


def test_parses_bare_ipv4_as_slash_32() -> None:
    assert str(parse_network("203.0.113.7")) == "203.0.113.7/32"


def test_parses_bare_ipv6_as_slash_128() -> None:
    assert str(parse_network("2001:db8::1")) == "2001:db8::1/128"


def test_rejects_host_bits_set() -> None:
    with pytest.raises(ValueError, match="host bits"):
        parse_network("1.2.3.4/24")


def test_finds_outer_and_inner_of_nested_networks() -> None:
    networks = [parse_network(text) for text in ["10.1.0.0/16", "10.0.0.0/8", "11.0.0.0/8"]]

    overlaps = find_overlaps(networks)

    assert [(str(outer), str(inner)) for outer, inner in overlaps] == [
        ("10.0.0.0/8", "10.1.0.0/16")
    ]


def test_pairs_every_ancestor_with_its_descendant() -> None:
    networks = [parse_network(text) for text in ["10.0.0.0/8", "10.1.0.0/16", "10.1.2.0/24"]]

    overlaps = find_overlaps(networks)

    assert [(str(outer), str(inner)) for outer, inner in overlaps] == [
        ("10.0.0.0/8", "10.1.0.0/16"),
        ("10.0.0.0/8", "10.1.2.0/24"),
        ("10.1.0.0/16", "10.1.2.0/24"),
    ]


def test_ignores_adjacent_and_equal_networks() -> None:
    networks = [parse_network(text) for text in ["10.0.0.0/25", "10.0.0.128/25", "10.0.0.0/25"]]

    assert find_overlaps(networks) == []


def test_does_not_mix_ip_versions_when_finding_overlaps() -> None:
    networks = [parse_network(text) for text in ["::/0", "0.0.0.0/0", "10.0.0.0/8"]]

    overlaps = find_overlaps(networks)

    assert [(str(outer), str(inner)) for outer, inner in overlaps] == [("0.0.0.0/0", "10.0.0.0/8")]


def test_finds_overlaps_in_a_large_sorted_list() -> None:
    networks = [parse_network(f"10.{index // 256}.{index % 256}.0/24") for index in range(3000)]
    networks.append(parse_network("10.5.0.0/16"))

    overlaps = find_overlaps(networks)

    assert len(overlaps) == 256


def test_collapses_adjacent_and_contained_networks_per_version() -> None:
    networks = [
        parse_network(text)
        for text in [
            "10.0.0.0/25",
            "10.0.0.128/25",
            "10.0.0.0/26",
            "2001:db8::/33",
            "2001:db8:8000::/33",
        ]
    ]

    collapsed = collapse(networks)

    assert [str(network) for network in collapsed] == ["10.0.0.0/24", "2001:db8::/32"]
