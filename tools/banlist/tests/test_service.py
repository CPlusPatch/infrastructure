from banlist.classify.service import ServiceIndex
from banlist.model import Published, Service
from banlist.ranges import parse_network


def entry(prefix: str, service: str, region: str | None = "r1", generic: bool = False) -> Published:
    return Published(parse_network(prefix), service, region, generic)


def lookup(published: list[Published], prefix: str) -> Service | None:
    return ServiceIndex(published).lookup(parse_network(prefix))


def test_a_published_range_holding_the_network_wins() -> None:
    published = [entry("10.0.0.0/8", "A"), entry("10.1.0.0/16", "B")]

    assert lookup(published, "10.1.2.0/24") == Service("B", "r1", 0)
    assert lookup(published, "10.2.0.0/24") == Service("A", "r1", 0)


def test_the_network_itself_counts_as_holding_it() -> None:
    assert lookup([entry("10.1.0.0/16", "B")], "10.1.0.0/16") == Service("B", "r1", 0)


def test_a_specific_service_beats_a_generic_one_for_the_same_range() -> None:
    published = [
        entry("10.0.0.0/24", "AMAZON", generic=True),
        entry("10.0.0.0/24", "EC2"),
    ]

    assert lookup(published, "10.0.0.0/24") == Service("EC2", "r1", 0)
    assert lookup(list(reversed(published)), "10.0.0.0/24") == Service("EC2", "r1", 0)


def test_a_region_beats_no_region_then_the_earlier_entry_wins() -> None:
    assert lookup([entry("10.0.0.0/24", "A", None), entry("10.0.0.0/24", "B")], "10.0.0.0/24") == (
        Service("B", "r1", 0)
    )
    assert lookup([entry("10.0.0.0/24", "A"), entry("10.0.0.0/24", "B")], "10.0.0.0/24") == (
        Service("A", "r1", 0)
    )


def test_a_smaller_published_range_beats_a_generic_one_holding_the_network() -> None:
    published = [entry("10.0.0.0/8", "AzureCloud", generic=True), entry("10.1.0.0/16", "S")]

    assert lookup(published, "10.1.0.0/24") == Service("S", "r1", 0)
    assert lookup(published, "10.9.0.0/24") == Service("AzureCloud", "r1", 0)


def test_the_service_covering_most_of_the_inside_ranges_wins_and_counts_the_others() -> None:
    published = [
        entry("10.0.0.0/26", "A"),
        entry("10.0.0.64/26", "B"),
        entry("10.0.0.128/25", "B"),
        entry("10.0.1.0/24", "C"),
    ]

    assert lookup(published, "10.0.0.0/24") == Service("B", "r1", 1)
    assert lookup(published, "10.0.0.0/23") == Service("C", "r1", 2)


def test_regions_of_a_service_count_as_separate_pairs() -> None:
    published = [entry("10.0.0.0/25", "A", "r1"), entry("10.0.0.128/25", "A", "r2")]

    assert lookup(published, "10.0.0.0/24") == Service("A", "r1", 1)


def test_an_equal_cover_goes_to_the_non_generic_service_and_then_the_earlier_one() -> None:
    published = [entry("10.0.0.0/25", "G", generic=True), entry("10.0.0.128/25", "S")]

    assert lookup(published, "10.0.0.0/24") == Service("S", "r1", 1)
    assert lookup(list(reversed(published)), "10.0.0.0/24") == Service("S", "r1", 1)
    assert lookup(
        [entry("10.0.0.0/25", "X"), entry("10.0.0.128/25", "Y")], "10.0.0.0/24"
    ) == Service("X", "r1", 1)


def test_an_inside_range_counts_once_with_its_best_entry() -> None:
    published = [entry("10.0.0.0/25", "AMAZON", generic=True), entry("10.0.0.0/25", "EC2")]

    assert lookup(published, "10.0.0.0/24") == Service("EC2", "r1", 0)


def test_nothing_overlapping_gives_none() -> None:
    published = [entry("10.0.0.0/24", "A"), entry("2001:db8::/32", "B")]

    assert lookup(published, "10.0.1.0/24") is None
    assert lookup(published, "9.255.255.0/24") is None
    assert lookup(published, "2001:db9::/32") is None
    assert lookup([], "10.0.0.0/24") is None


def test_the_versions_are_kept_apart() -> None:
    published = [entry("10.0.0.0/8", "A"), entry("2001:db8::/32", "B")]

    assert lookup(published, "2001:db8:1::/48") == Service("B", "r1", 0)
    assert lookup(published, "::/0") == Service("B", "r1", 0)
    assert lookup(published, "0.0.0.0/0") == Service("A", "r1", 0)
