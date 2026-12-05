import json
from pathlib import Path

import pytest

from banlist.cli import main
from banlist.commands.update import run
from banlist.lock import read_lock
from banlist.model import RangeInfo
from banlist.ranges import parse_network
from banlist.sources import SourceError
from banlist.sources.cache import Check, Fetch, Fetched

FIRST_RUN = [
    "1.2.3.0/24: AS123, Example Hosting, US, hosting -> "
    "AS64500, Example Hosting Inc, US, hosting (and 1 more)",
    "66.249.64.0/27: AS15169, Google, US, crawler -> AS15169, GOOGLE, US, content",
    "203.0.113.7/32: AS64511, Documentation, ZZ, unknown -> not routed",
    "2001:db8::/32: AS64496, Example ISP, DE, isp (and 2 more) -> "
    "AS64496, Example ISP, DE, isp (and 1 more)",
    "4 ranges, 4 changed",
]


def output(capsys: pytest.CaptureFixture[str]) -> list[str]:
    return capsys.readouterr().out.splitlines()


def test_writes_the_tags_and_the_sources(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    code = run(data_dir, fetch)

    lock = read_lock(data_dir / "banlist.lock.json")
    assert code == 0
    assert output(capsys) == FIRST_RUN
    assert set(lock.sources) == {"ip2asn-v4", "ip2asn-v6", "peeringdb"}
    assert lock.sources["peeringdb"].fetched == "2026-12-06"
    assert len(lock.sources["peeringdb"].sha256) == 64
    assert lock.ranges[parse_network("1.2.3.0/24")] == RangeInfo(
        64500, "Example Hosting Inc", "US", "hosting", 1
    )
    assert lock.ranges[parse_network("203.0.113.7/32")] is None


def test_a_second_run_changes_nothing(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    run(data_dir, fetch)
    capsys.readouterr()
    before = (data_dir / "banlist.lock.json").read_bytes()

    code = run(data_dir, fetch)

    assert code == 0
    assert output(capsys) == ["4 ranges, 0 changed"]
    assert (data_dir / "banlist.lock.json").read_bytes() == before


def test_drops_unlisted_ranges_and_keeps_asns_and_imports(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    old = read_lock(data_dir / "banlist.lock.json")
    path = data_dir / "banlist.lock.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    data["ranges"]["9.9.9.0/24"] = None
    path.write_text(json.dumps(data), encoding="utf-8")

    run(data_dir, fetch)

    lock = read_lock(path)
    assert parse_network("9.9.9.0/24") not in lock.ranges
    assert "9.9.9.0/24: not routed -> removed" in output(capsys)
    assert lock.asns == old.asns
    assert lock.imports == old.imports


def test_a_new_range_is_marked_new(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    run(data_dir, fetch)
    capsys.readouterr()
    with (data_dir / "ips.txt").open("a", encoding="utf-8") as file:
        file.write("1.2.4.0/24\n")

    run(data_dir, fetch)

    assert output(capsys) == [
        "1.2.4.0/24: new -> AS64502, Neighbour, US, unknown",
        "5 ranges, 1 changed",
    ]


def test_a_missing_lock_file_starts_empty(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    (data_dir / "banlist.lock.json").unlink()

    code = run(data_dir, fetch)

    lock = read_lock(data_dir / "banlist.lock.json")
    assert code == 0
    assert lock.asns == {}
    assert lock.imports == {}
    assert output(capsys)[0].startswith("1.2.3.0/24: new -> ")


def test_applies_curated_asns(data_dir: Path, fetch: Fetch) -> None:
    (data_dir / "asns.toml").write_text(
        '[64500]\nkind = "isp"\nname = "Curated Name"\n', encoding="utf-8"
    )

    run(data_dir, fetch)

    info = read_lock(data_dir / "banlist.lock.json").ranges[parse_network("1.2.3.0/24")]
    assert info == RangeInfo(64500, "Curated Name", "US", "isp", 1)


def test_invalid_rules_fail_without_writing_the_lock(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    (data_dir / "ips.txt").write_text("not-an-ip\n", encoding="utf-8")
    before = (data_dir / "banlist.lock.json").read_bytes()

    code = run(data_dir, fetch)

    assert code == 1
    assert "invalid network" in capsys.readouterr().err
    assert (data_dir / "banlist.lock.json").read_bytes() == before


def test_a_source_error_is_one_line_without_a_traceback(
    data_dir: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    def offline(name: str, url: str, _check: Check | None = None) -> Fetched:
        msg = f"{name}: cannot download {url}: offline"
        raise SourceError(msg)

    code = run(data_dir, offline)

    assert code == 1
    assert capsys.readouterr().err == (
        "error: ip2asn-v4: cannot download https://iptoasn.com/data/ip2asn-v4.tsv.gz: offline\n"
    )


def test_the_cli_runs_update(data_dir: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    calls: list[Path] = []

    def fake(directory: Path) -> int:
        calls.append(directory)

        return 0

    monkeypatch.setattr("banlist.commands.update.run", fake)

    code = main(["update", str(data_dir)])

    assert code == 0
    assert calls == [data_dir]


def test_a_range_listed_in_two_files_is_locked_once(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    with (data_dir / "googlebot-ips.txt").open("a", encoding="utf-8") as file:
        file.write("1.2.3.0/24\n")

    run(data_dir, fetch)

    lock = read_lock(data_dir / "banlist.lock.json")
    assert len(lock.ranges) == 4
    assert output(capsys)[-1] == "4 ranges, 4 changed"


def test_tags_ipv4_and_ipv6_ranges_from_their_own_tables(data_dir: Path, fetch: Fetch) -> None:
    run(data_dir, fetch)

    lock = read_lock(data_dir / "banlist.lock.json")
    v6 = lock.ranges[parse_network("2001:db8::/32")]
    v4 = lock.ranges[parse_network("66.249.64.0/27")]
    assert v6 == RangeInfo(64496, "Example ISP", "DE", "isp", 1)
    assert v4 == RangeInfo(15169, "GOOGLE", "US", "content", 0)
