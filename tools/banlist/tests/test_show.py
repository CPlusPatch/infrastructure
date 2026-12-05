from pathlib import Path

import pytest

from banlist.cli import main
from banlist.commands.show import run
from banlist.lock import LOCK_FILE, read_lock, write_lock
from banlist.model import Lock
from banlist.ranges import parse_network


def test_prints_each_listed_range_with_its_tag(
    data_dir: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    code = run(data_dir)

    assert code == 0
    assert capsys.readouterr().out.splitlines() == [
        "1.2.3.0/24 # AS123, Example Hosting, US, hosting",
        "2001:db8::/32 # AS64496, Example ISP, DE, isp (and 2 more)",
        "66.249.64.0/27 # AS15169, Google, US, crawler",
        "203.0.113.7/32 # AS64511, Documentation, ZZ, unknown",
    ]


def test_a_range_missing_from_the_lock_is_marked(
    data_dir: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    with (data_dir / "ips.txt").open("a", encoding="utf-8") as file:
        file.write("10.0.0.0/8\n1.2.3.0/24\n")

    run(data_dir)

    lines = capsys.readouterr().out.splitlines()
    assert "10.0.0.0/8 # not in the lock file" in lines
    assert len(lines) == 5


def test_an_unrouted_range_is_marked(data_dir: Path, capsys: pytest.CaptureFixture[str]) -> None:
    lock = read_lock(data_dir / LOCK_FILE)
    ranges = {**lock.ranges, parse_network("203.0.113.7/32"): None}
    write_lock(data_dir / LOCK_FILE, Lock(lock.sources, ranges, lock.asns, lock.imports))

    run(data_dir)

    assert "203.0.113.7/32 # not routed" in capsys.readouterr().out.splitlines()


def test_a_missing_lock_file_exits_with_one(
    data_dir: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    (data_dir / "banlist.lock.json").unlink()

    code = run(data_dir)

    assert code == 1
    assert "banlist.lock.json: error: cannot read file" in capsys.readouterr().err


def test_the_cli_runs_show(data_dir: Path, capsys: pytest.CaptureFixture[str]) -> None:
    code = main(["show", str(data_dir)])

    assert code == 0
    assert capsys.readouterr().out.startswith("1.2.3.0/24 # ")
