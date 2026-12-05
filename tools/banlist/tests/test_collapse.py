from collections.abc import Mapping
from dataclasses import replace
from pathlib import Path

import pytest

from banlist.cli import main
from banlist.commands.check import check
from banlist.commands.collapse import run
from banlist.lock import LOCK_FILE, read_lock, write_lock
from banlist.model import Lock, RangeInfo, Service
from banlist.ranges import parse_network

HOSTING = RangeInfo(64500, "Example Hosting Inc", "US", "hosting", 1)
LIST = (
    "# Scanners\r\n"
    "1.2.3.128/25\n"
    "\n"
    "1.2.3.0/25  # first half\n"
    "1.2.4.0/24\n"
    "1.2.5.0/24\n"
    "1.2.6.0/24\n"
    "2001:db8::/33\n"
    "2001:db8:8000::/33\n"
)


def prepare(data_dir: Path) -> None:
    (data_dir / "ips.txt").write_bytes(LIST.encode("utf-8"))
    lock = read_lock(data_dir / LOCK_FILE)
    tags = {
        "1.2.3.0/25": HOSTING,
        "1.2.3.128/25": RangeInfo(64500, "Example Hosting Inc", "US", "hosting", 3),
        "1.2.4.0/24": RangeInfo(64502, "Neighbour", "US", "isp", 0),
        "1.2.5.0/24": None,
        "1.2.6.0/24": None,
        "2001:db8::/33": RangeInfo(64496, "Example ISP", "DE", "isp", 0),
        "2001:db8:8000::/33": RangeInfo(64496, "Example ISP", "DE", "isp", 2),
    }
    ranges = {parse_network(text): info for text, info in tags.items()}
    ranges.update({n: i for n, i in lock.ranges.items() if str(n) in {"66.249.64.0/27"}})
    ranges[parse_network("203.0.113.7/32")] = None
    write_lock(data_dir / LOCK_FILE, Lock(lock.sources, ranges, lock.asns, lock.imports))


def test_merges_ranges_with_the_same_tag(
    data_dir: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    prepare(data_dir)

    code = run(data_dir)

    assert code == 0
    assert capsys.readouterr().out.splitlines() == [
        "1.2.3.0/24 <- 1.2.3.0/25, 1.2.3.128/25",
        "2001:db8::/32 <- 2001:db8::/33, 2001:db8:8000::/33",
        "4 lines merged, 2 removed",
    ]
    assert (data_dir / "ips.txt").read_bytes() == (
        b"# Scanners\r\n1.2.3.0/24\n\n1.2.4.0/24\n1.2.5.0/24\n1.2.6.0/24\n2001:db8::/32\n"
    )


def test_keeps_the_comment_of_the_first_line(
    data_dir: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    prepare(data_dir)
    (data_dir / "ips.txt").write_text("1.2.3.0/25  # first half\n1.2.3.128/25  # second\n")

    run(data_dir)

    assert (data_dir / "ips.txt").read_text() == "1.2.3.0/24  # first half\n"
    assert capsys.readouterr().out.splitlines()[-1] == "2 lines merged, 1 removed"


def test_updates_the_lock_and_check_finds_no_new_problem(data_dir: Path) -> None:
    prepare(data_dir)
    before = {finding.message for finding in check(data_dir)}

    run(data_dir)

    lock = read_lock(data_dir / LOCK_FILE)
    assert lock.ranges[parse_network("1.2.3.0/24")] == RangeInfo(
        64500, "Example Hosting Inc", "US", "hosting", 3
    )
    assert parse_network("1.2.3.0/25") not in lock.ranges
    assert lock.ranges[parse_network("1.2.5.0/24")] is None
    assert lock.asns == {15169: (parse_network("66.249.64.0/27"),)}
    assert not [finding for finding in check(data_dir) if finding.severity == "error"]
    assert {finding.message for finding in check(data_dir)} <= before | {"1.2.3.0/24 is not routed"}


def test_a_second_run_changes_nothing(data_dir: Path, capsys: pytest.CaptureFixture[str]) -> None:
    prepare(data_dir)
    run(data_dir)
    capsys.readouterr()
    files = {path: path.read_bytes() for path in data_dir.iterdir()}

    code = run(data_dir)

    assert code == 0
    assert capsys.readouterr().out == "nothing to merge\n"
    assert {path: path.read_bytes() for path in data_dir.iterdir()} == files


def test_untagged_ranges_never_merge(data_dir: Path, capsys: pytest.CaptureFixture[str]) -> None:
    prepare(data_dir)
    (data_dir / "ips.txt").write_text("1.2.5.0/24\n1.2.6.0/24\n1.2.7.0/24\n")

    run(data_dir)

    assert capsys.readouterr().out == "nothing to merge\n"


def test_duplicates_and_nested_entries_are_parts(
    data_dir: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    prepare(data_dir)
    (data_dir / "ips.txt").write_text("1.2.3.0/25\n1.2.3.0/24\n1.2.3.0/25\n")
    lock = read_lock(data_dir / LOCK_FILE)
    ranges = {**lock.ranges, parse_network("1.2.3.0/24"): HOSTING}
    write_lock(data_dir / LOCK_FILE, Lock(lock.sources, ranges, lock.asns, lock.imports))

    run(data_dir)

    assert (data_dir / "ips.txt").read_text() == "1.2.3.0/24\n"
    assert capsys.readouterr().out.splitlines() == [
        "1.2.3.0/24 <- 1.2.3.0/24, 1.2.3.0/25, 1.2.3.0/25",
        "3 lines merged, 2 removed",
    ]


def test_the_cli_runs_collapse(data_dir: Path, capsys: pytest.CaptureFixture[str]) -> None:
    code = main(["collapse", str(data_dir)])

    assert code == 0
    assert capsys.readouterr().out == "nothing to merge\n"


def set_ranges(data_dir: Path, tags: Mapping[str, RangeInfo | None]) -> None:
    lock = read_lock(data_dir / LOCK_FILE)
    ranges = {parse_network(text): info for text, info in tags.items()}
    write_lock(data_dir / LOCK_FILE, Lock(lock.sources, ranges, lock.asns, lock.imports))


PARTS = {"1.2.3.0/25": HOSTING, "1.2.3.128/25": HOSTING}


def test_the_same_parts_in_two_files_merge_in_both(data_dir: Path) -> None:
    (data_dir / "ips.txt").write_text("1.2.3.0/25\n1.2.3.128/25\n", encoding="utf-8")
    (data_dir / "googlebot-ips.txt").write_text("1.2.3.128/25\n1.2.3.0/25\n", encoding="utf-8")
    set_ranges(data_dir, PARTS)

    code = run(data_dir)

    lock = read_lock(data_dir / LOCK_FILE)
    assert code == 0
    assert (data_dir / "ips.txt").read_text(encoding="utf-8") == "1.2.3.0/24\n"
    assert (data_dir / "googlebot-ips.txt").read_text(encoding="utf-8") == "1.2.3.0/24\n"
    assert list(lock.ranges) == [parse_network("1.2.3.0/24")]


def test_a_file_that_cannot_merge_stays_the_same(data_dir: Path) -> None:
    (data_dir / "ips.txt").write_text("1.2.3.0/25\n1.2.3.128/25\n", encoding="utf-8")
    (data_dir / "googlebot-ips.txt").write_text("1.2.3.128/25\n", encoding="utf-8")
    set_ranges(data_dir, PARTS)
    other = (data_dir / "googlebot-ips.txt").read_bytes()

    run(data_dir)

    lock = read_lock(data_dir / LOCK_FILE)
    assert (data_dir / "googlebot-ips.txt").read_bytes() == other
    assert (data_dir / "ips.txt").read_text(encoding="utf-8") == "1.2.3.0/24\n"
    assert set(lock.ranges) == {parse_network("1.2.3.0/24"), parse_network("1.2.3.128/25")}


def test_a_file_without_a_final_newline_keeps_that_way(data_dir: Path) -> None:
    (data_dir / "ips.txt").write_bytes(b"# c\n1.2.3.0/25\n1.2.3.128/25")
    set_ranges(data_dir, PARTS)

    run(data_dir)

    assert (data_dir / "ips.txt").read_bytes() == b"# c\n1.2.3.0/24"


def test_a_crlf_line_keeps_its_comment_and_ending(data_dir: Path) -> None:
    (data_dir / "ips.txt").write_bytes(b"1.2.3.0/25  # c\r\n1.2.3.128/25\r\n")
    set_ranges(data_dir, PARTS)

    run(data_dir)

    assert (data_dir / "ips.txt").read_bytes() == b"1.2.3.0/24  # c\r\n"


def test_ranges_with_different_services_do_not_merge(
    data_dir: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    prepare(data_dir)
    lock = read_lock(data_dir / LOCK_FILE)
    ranges = dict(lock.ranges)
    ranges[parse_network("1.2.3.0/25")] = replace(HOSTING, service=Service("EC2", "us-east-1", 1))
    ranges[parse_network("1.2.3.128/25")] = replace(HOSTING, service=Service("EC2", "eu-west-1", 0))
    ranges[parse_network("2001:db8::/33")] = replace(
        HOSTING, asn=64496, service=Service("EC2", "us-east-1", 0)
    )
    ranges[parse_network("2001:db8:8000::/33")] = replace(HOSTING, asn=64496)
    write_lock(data_dir / LOCK_FILE, Lock(lock.sources, ranges, lock.asns, lock.imports))

    run(data_dir)

    assert "nothing to merge" in capsys.readouterr().out


def test_merged_ranges_keep_the_service_with_the_most_others(data_dir: Path) -> None:
    prepare(data_dir)
    lock = read_lock(data_dir / LOCK_FILE)
    ranges = dict(lock.ranges)
    ranges[parse_network("1.2.3.0/25")] = replace(HOSTING, service=Service("EC2", "us-east-1", 1))
    ranges[parse_network("1.2.3.128/25")] = replace(HOSTING, service=Service("EC2", "us-east-1", 4))
    write_lock(data_dir / LOCK_FILE, Lock(lock.sources, ranges, lock.asns, lock.imports))

    run(data_dir)

    merged = read_lock(data_dir / LOCK_FILE).ranges[parse_network("1.2.3.0/24")]
    assert merged is not None
    assert merged.service == Service("EC2", "us-east-1", 4)
