import json
from pathlib import Path

import pytest

from banlist.lock import LockError, dump_lock, parse_lock, read_lock, write_lock
from banlist.model import ImportLock, Lock, RangeInfo, Service, Source
from banlist.ranges import parse_network

LOCK_PATH = Path("banlist.lock.json")
SHA = "a" * 64


def lock_data() -> dict[str, object]:
    return {
        "version": 1,
        "sources": {"ip2asn-v4": {"fetched": "2026-12-05", "sha256": SHA}},
        "ranges": {
            "1.2.3.0/24": {
                "asn": 123,
                "owner": "Example",
                "country": "US",
                "kind": "cloud",
                "others": 0,
            },
            "5.6.7.0/24": None,
        },
        "asns": {"17621": ["58.32.0.0/13"]},
        "imports": {
            "googlebot": {"fetched": "2026-12-05", "sha256": SHA, "ranges": ["66.249.64.0/27"]}
        },
    }


def problems_of(data: object) -> list[str]:
    with pytest.raises(LockError) as raised:
        parse_lock(json.dumps(data), LOCK_PATH)

    return [str(problem) for problem in raised.value.problems]


def test_reads_the_valid_fixture() -> None:
    path = Path(__file__).parent / "fixtures" / "ok" / "banlist.lock.json"

    lock = read_lock(path)

    assert lock.ranges[parse_network("1.2.3.0/24")] == RangeInfo(
        123, "Example Hosting", "US", "hosting", 0
    )
    assert lock.asns[15169] == (parse_network("66.249.64.0/27"),)
    assert lock.sources["ip2asn-v4"].fetched == "2026-12-05"


def test_writing_a_read_file_is_byte_identical(tmp_path: Path) -> None:
    source = Path(__file__).parent / "fixtures" / "ok" / "banlist.lock.json"
    target = tmp_path / "banlist.lock.json"

    write_lock(target, read_lock(source))

    assert target.read_bytes() == source.read_bytes()


def test_unsorted_input_is_written_sorted_with_one_line_per_range() -> None:
    data = lock_data()
    data["ranges"] = {
        "2001:db8::/32": None,
        "10.0.0.0/16": None,
        "9.0.0.0/8": None,
        "10.0.0.0/8": None,
    }

    output = dump_lock(parse_lock(json.dumps(data), LOCK_PATH))

    assert output.endswith("}\n")
    assert [line.strip().rstrip(",") for line in output.splitlines() if "null" in line] == [
        '"9.0.0.0/8": null',
        '"10.0.0.0/8": null',
        '"10.0.0.0/16": null',
        '"2001:db8::/32": null',
    ]


def test_writes_and_reads_back_an_empty_lock(tmp_path: Path) -> None:
    path = tmp_path / "banlist.lock.json"
    empty = Lock(sources={}, ranges={}, asns={}, imports={})

    write_lock(path, empty)

    assert read_lock(path) == empty
    assert '"ranges": {}' in path.read_text(encoding="utf-8")


def test_keeps_null_for_unrouted_ranges() -> None:
    lock = parse_lock(json.dumps(lock_data()), LOCK_PATH)

    assert lock.ranges[parse_network("5.6.7.0/24")] is None


def test_round_trips_every_section() -> None:
    lock = Lock(
        sources={"a": Source("2026-01-02", SHA)},
        ranges={parse_network("1.0.0.0/8"): RangeInfo(1, "Ünï", "FR", "non-profit", 3)},
        asns={1: (parse_network("1.0.0.0/8"),)},
        imports={"x": ImportLock("2026-01-02", SHA, (parse_network("2001:db8::/32"),))},
    )

    assert parse_lock(dump_lock(lock), LOCK_PATH) == lock


def test_rejects_invalid_json_with_its_line() -> None:
    with pytest.raises(LockError) as raised:
        parse_lock('{\n  "version": 1,\n  oops\n}\n', LOCK_PATH)

    assert str(raised.value.problems[0]).startswith(f"{LOCK_PATH}:3: invalid JSON")


def test_rejects_unknown_and_missing_keys() -> None:
    data = lock_data()
    del data["asns"]
    data["extra"] = 1

    problems = problems_of(data)

    assert sorted(problems) == [
        f'{LOCK_PATH}: lock: missing key "asns"',
        f'{LOCK_PATH}: lock: unknown key "extra"',
    ]


def test_rejects_other_versions() -> None:
    data = lock_data()
    data["version"] = 2

    assert problems_of(data) == [f"{LOCK_PATH}: version: must be 1"]


def test_rejects_unknown_kind() -> None:
    data = lock_data()
    data["ranges"] = {
        "1.2.3.0/24": {"asn": 1, "owner": "x", "country": "US", "kind": "bank", "others": 0}
    }

    assert "kind must be one of the known kinds" in problems_of(data)[0]


def test_rejects_network_not_written_canonically() -> None:
    data = lock_data()
    data["asns"] = {"1": ["2001:DB8::/32"]}

    assert 'must be written as "2001:db8::/32"' in problems_of(data)[0]


def test_collects_every_problem_in_one_error() -> None:
    data = lock_data()
    data["sources"] = {"a": {"fetched": "yesterday", "sha256": "abc"}}
    data["ranges"] = {
        "1.2.3.4/24": None,
        "5.6.7.0/24": {"asn": "x", "owner": 1, "country": 2, "kind": "bank", "others": -1},
    }
    data["asns"] = {"abc": []}
    data["imports"] = {"g": {"fetched": "2026-12-05", "sha256": SHA, "ranges": ["nope"]}}

    problems = problems_of(data)

    assert len(problems) == 10


def test_reports_non_utf8_lock_file(tmp_path: Path) -> None:
    path = tmp_path / "banlist.lock.json"
    path.write_bytes(b"\xff\xfe")

    with pytest.raises(LockError) as raised:
        read_lock(path)

    assert [str(problem) for problem in raised.value.problems] == [f"{path}: not valid UTF-8"]


@pytest.mark.parametrize("section", ["sources", "ranges", "asns", "imports"])
def test_rejects_a_null_section(section: str) -> None:
    data = lock_data()
    data[section] = None

    assert problems_of(data) == [f"{LOCK_PATH}: {section}: must be an object"]


@pytest.mark.parametrize("key", ["015169", "0", "00"])
def test_rejects_non_canonical_asn_keys(key: str) -> None:
    data = lock_data()
    data["asns"] = {key: []}

    assert problems_of(data) == [f'{LOCK_PATH}: asns "{key}": key must be an AS number']


def test_writes_asns_in_numeric_order() -> None:
    data = lock_data()
    data["asns"] = {"1000": [], "999": []}

    output = dump_lock(parse_lock(json.dumps(data), LOCK_PATH))

    assert output.index('"999"') < output.index('"1000"')


def test_writing_leaves_no_temp_files_and_replaces_the_old_content(tmp_path: Path) -> None:
    target = tmp_path / "banlist.lock.json"
    target.write_text("old", encoding="utf-8")
    lock = read_lock(Path(__file__).parent / "fixtures" / "ok" / "banlist.lock.json")

    write_lock(target, lock)

    assert [path.name for path in tmp_path.iterdir()] == ["banlist.lock.json"]
    assert read_lock(target) == lock
    assert target.stat().st_mode & 0o777 == 0o644


def test_round_trips_a_service_with_and_without_a_region() -> None:
    lock = Lock(
        sources={},
        ranges={
            parse_network("1.0.0.0/8"): RangeInfo(
                1, "A", "FR", "cloud", 0, Service("EC2", "eu", 2)
            ),
            parse_network("2.0.0.0/8"): RangeInfo(
                2, "B", "FR", "cloud", 0, Service("Front", None, 0)
            ),
            parse_network("3.0.0.0/8"): RangeInfo(3, "C", "FR", "cloud", 0),
        },
        asns={},
        imports={},
    )

    text = dump_lock(lock)

    assert parse_lock(text, LOCK_PATH) == lock
    assert text.count('"service"') == 2
    assert '"service": {"name": "Front", "others": 0, "region": null}' in text


@pytest.mark.parametrize(
    ("service", "message"),
    [
        ("EC2", "service must be an object"),
        ({"name": "", "region": None, "others": 0}, "service: name must be a non-empty string"),
        ({"name": "EC2", "region": 1, "others": 0}, "service: region must be null or a non-empty"),
        ({"name": "EC2", "region": "", "others": 0}, "service: region must be null or a non-empty"),
        ({"name": "EC2", "region": None, "others": -1}, "service: others must be a non-negative"),
        ({"name": "EC2", "region": None, "others": True}, "service: others must be a non-negative"),
        ({"name": "EC2", "region": None, "others": 0, "x": 1}, 'service: unknown key "x"'),
        (None, "service must be an object"),
    ],
)
def test_rejects_an_invalid_service(service: object, message: str) -> None:
    data = lock_data()
    data["ranges"] = {
        "1.2.3.0/24": {
            "asn": 1,
            "owner": "x",
            "country": "US",
            "kind": "cloud",
            "others": 0,
            "service": service,
        }
    }

    assert message in problems_of(data)[0]
