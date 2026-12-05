from pathlib import Path

import pytest

from banlist.cli import main
from banlist.commands.stats import run
from banlist.lock import LOCK_FILE, read_lock, write_lock
from banlist.model import Lock
from banlist.ranges import parse_network


def test_counts_by_kind_country_and_as(data_dir: Path, capsys: pytest.CaptureFixture[str]) -> None:
    code = run(data_dir)

    assert code == 0
    assert capsys.readouterr().out.splitlines() == [
        "4 ranges, 289 IPv4 addresses",
        "kind",
        "       1            32  crawler",
        "       1           256  hosting",
        "       1             0  isp",
        "       1             1  unknown",
        "country",
        "       2           288  US",
        "       1             0  DE",
        "       1             1  ZZ",
        "AS",
        "       1           256  AS123 Example Hosting",
        "       1            32  AS15169 Google",
        "       1             0  AS64496 Example ISP",
        "       1             1  AS64511 Documentation",
    ]


def test_top_limits_country_and_as_but_not_kind(
    data_dir: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    code = run(data_dir, top=1)

    assert code == 0
    assert capsys.readouterr().out.splitlines() == [
        "4 ranges, 289 IPv4 addresses",
        "kind",
        "       1            32  crawler",
        "       1           256  hosting",
        "       1             0  isp",
        "       1             1  unknown",
        "country",
        "       2           288  US",
        "  and 2 more",
        "AS",
        "       1           256  AS123 Example Hosting",
        "  and 3 more",
    ]


def test_an_unrouted_range_counts_as_not_routed(
    data_dir: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    lock = read_lock(data_dir / LOCK_FILE)
    ranges = {**lock.ranges, parse_network("203.0.113.7/32"): None}
    write_lock(data_dir / LOCK_FILE, Lock(lock.sources, ranges, lock.asns, lock.imports))

    run(data_dir)

    out = capsys.readouterr().out.splitlines()
    assert out.count("       1             1  not routed") == 3


def test_a_range_missing_from_the_lock_has_its_own_label(
    data_dir: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    with (data_dir / "ips.txt").open("a", encoding="utf-8") as file:
        file.write("10.0.0.0/8\n")

    run(data_dir)

    out = capsys.readouterr().out.splitlines()
    assert out[0] == "5 ranges, 16777505 IPv4 addresses"
    assert out.count("       1      16777216  not in the lock file") == 3


def test_the_cli_passes_top(monkeypatch: pytest.MonkeyPatch) -> None:
    calls: list[tuple[Path, int]] = []

    def fake(directory: Path, top: int) -> int:
        calls.append((directory, top))

        return 0

    monkeypatch.setattr("banlist.commands.stats.run", fake)

    assert main(["stats", "dir", "--top", "3"]) == 0
    assert main(["stats", "dir"]) == 0
    assert calls == [(Path("dir"), 3), (Path("dir"), 10)]


@pytest.mark.parametrize("text", ["0", "-1", "x"])
def test_the_cli_rejects_a_top_below_one(text: str, capsys: pytest.CaptureFixture[str]) -> None:
    with pytest.raises(SystemExit) as exit_info:
        main(["stats", "dir", "--top", text])

    assert exit_info.value.code == 2
    assert "invalid count" in capsys.readouterr().err
