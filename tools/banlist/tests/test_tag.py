import io
from pathlib import Path

import pytest

from banlist.cli import main
from banlist.commands.tag import parse_ranges, run
from banlist.ranges import parse_network
from banlist.sources import SourceError
from banlist.sources.cache import Check, Fetch, Fetched


def test_prints_a_tag_per_range(fetch: Fetch, capsys: pytest.CaptureFixture[str]) -> None:
    code = run(["1.2.3.0/24", "203.0.113.7"], None, fetch)

    assert code == 0
    assert capsys.readouterr().out.splitlines() == [
        "1.2.3.0/24 # AS64500, Example Hosting Inc, US, hosting (and 1 more), "
        "EC2 us-east-1 (and 1 more)",
        "203.0.113.7/32 # not routed",
    ]


def test_reads_stdin_without_comments_and_blank_lines(
    fetch: Fetch, capsys: pytest.CaptureFixture[str], monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setattr(
        "sys.stdin", io.StringIO("# header\n\n66.249.64.0/27  # google\n  203.0.113.7\n")
    )

    code = run(["-"], None, fetch)

    assert code == 0
    assert capsys.readouterr().out.splitlines() == [
        "66.249.64.0/27 # AS15169, GOOGLE, US, content, Google Cloud us-central1",
        "203.0.113.7/32 # not routed",
    ]


def test_an_invalid_range_exits_with_two_and_one_line(
    fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    code = run(["1.2.3.0/24", "nope"], None, fetch)

    captured = capsys.readouterr()
    assert code == 2
    assert captured.out == ""
    assert captured.err.startswith('error: invalid range "nope"')
    assert len(captured.err.splitlines()) == 1


def test_normalizes_and_removes_duplicates_keeping_the_order() -> None:
    assert parse_ranges(["1.2.3.9/24", "10.0.0.1", "1.2.3.0/24"]) == [
        parse_network("1.2.3.0/24"),
        parse_network("10.0.0.1/32"),
    ]


def test_data_applies_asns_toml(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    (data_dir / "asns.toml").write_text('[64500]\nkind = "isp"\n', encoding="utf-8")

    run(["1.2.3.0/24"], data_dir, fetch)

    assert capsys.readouterr().out == (
        "1.2.3.0/24 # AS64500, Example Hosting Inc, US, isp (and 1 more), "
        "EC2 us-east-1 (and 1 more)\n"
    )


def test_invalid_asns_toml_exits_with_one(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    (data_dir / "asns.toml").write_text('[64500]\nkind = "bank"\n', encoding="utf-8")

    code = run(["1.2.3.0/24"], data_dir, fetch)

    assert code == 1
    assert "kind must be one of" in capsys.readouterr().err


def test_the_cli_passes_ranges_and_data(monkeypatch: pytest.MonkeyPatch) -> None:
    calls: list[tuple[list[str], Path | None]] = []

    def fake(ranges: list[str], data: Path | None) -> int:
        calls.append((ranges, data))

        return 0

    monkeypatch.setattr("banlist.commands.tag.run", fake)

    code = main(["tag", "--data", "dir", "1.2.3.0/24", "-"])

    assert code == 0
    assert calls == [(["1.2.3.0/24", "-"], Path("dir"))]


def test_tags_an_ipv6_range_without_data(fetch: Fetch, capsys: pytest.CaptureFixture[str]) -> None:
    code = run(["2001:db8:1::/48"], None, fetch)

    assert code == 0
    assert (
        capsys.readouterr().out
        == "2001:db8:1::/48 # AS64496, Example ISP, DE, isp, AzureStorage westeurope\n"
    )


def test_a_source_error_exits_with_one_line(capsys: pytest.CaptureFixture[str]) -> None:
    def offline(name: str, _url: str, _check: Check | None = None) -> Fetched:
        msg = f"{name}: cannot download"
        raise SourceError(msg)

    code = run(["1.2.3.0/24"], None, offline)

    captured = capsys.readouterr()
    assert code == 1
    assert captured.out == ""
    assert captured.err == "error: ip2asn-v4: cannot download\n"


def test_an_os_error_from_the_cache_exits_with_one_line(
    capsys: pytest.CaptureFixture[str],
) -> None:
    def broken(_name: str, _url: str, _check: Check | None = None) -> Fetched:
        raise PermissionError(13, "Permission denied", "/cache/ip2asn-v4")

    code = run(["1.2.3.0/24"], None, broken)

    assert code == 1
    assert capsys.readouterr().err == "/cache/ip2asn-v4: Permission denied\n"


def test_an_os_error_without_a_file_name_is_reported(capsys: pytest.CaptureFixture[str]) -> None:
    def broken(_name: str, _url: str, _check: Check | None = None) -> Fetched:
        msg = "disk full"
        raise OSError(msg)

    code = run(["1.2.3.0/24"], None, broken)

    assert code == 1
    assert capsys.readouterr().err == "error: disk full\n"
