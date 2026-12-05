import json
from pathlib import Path

import pytest

from banlist.cli import main
from banlist.commands.update import run
from banlist.lock import read_lock
from banlist.model import RangeInfo, Service
from banlist.ranges import parse_network
from banlist.sources import SourceError
from banlist.sources.cache import Check, Fetch, Fetched

FIRST_RUN = [
    "1.2.3.0/24: AS123, Example Hosting, US, hosting -> "
    "AS64500, Example Hosting Inc, US, hosting (and 1 more), EC2 us-east-1 (and 1 more)",
    "66.249.64.0/27: AS15169, Google, US, crawler -> "
    "AS15169, GOOGLE, US, content, Google Cloud us-central1",
    "203.0.113.7/32: AS64511, Documentation, ZZ, unknown -> not routed",
    "2001:db8::/32: AS64496, Example ISP, DE, isp (and 2 more) -> "
    "AS64496, Example ISP, DE, isp (and 1 more), AzureStorage westeurope (and 1 more)",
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
    assert set(lock.sources) == {
        "ip2asn-v4",
        "ip2asn-v6",
        "peeringdb",
        "aws-ip-ranges",
        "gcp-cloud",
        "azure-service-tags",
    }
    assert lock.sources["peeringdb"].fetched == "2026-12-06"
    assert len(lock.sources["peeringdb"].sha256) == 64
    assert lock.ranges[parse_network("1.2.3.0/24")] == RangeInfo(
        64500, "Example Hosting Inc", "US", "hosting", 1, Service("EC2", "us-east-1", 1)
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


def test_drops_unlisted_ranges(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    path = data_dir / "banlist.lock.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    data["ranges"]["9.9.9.0/24"] = None
    path.write_text(json.dumps(data), encoding="utf-8")

    run(data_dir, fetch)

    assert parse_network("9.9.9.0/24") not in read_lock(path).ranges
    assert "9.9.9.0/24: not routed -> removed" in output(capsys)


def test_fills_the_asns_with_every_route_of_the_referenced_ases(
    data_dir: Path, fetch: Fetch
) -> None:
    (data_dir / "banlist.lock.json").unlink()
    rules = data_dir / "rules.toml"
    rules.write_text(
        rules.read_text(encoding="utf-8").replace(
            'file = "googlebot-ips.txt", asns = [15169]',
            'file = "googlebot-ips.txt", asns = [15169, 64496]',
        ),
        encoding="utf-8",
    )

    run(data_dir, fetch)

    lock = read_lock(data_dir / "banlist.lock.json")
    assert lock.asns == {
        15169: (parse_network("66.249.64.0/27"),),
        64496: (parse_network("2001:db8::/33"),),
    }


def test_fills_the_imports_from_the_fetched_file(data_dir: Path, fetch: Fetch) -> None:
    run(data_dir, fetch)

    imported = read_lock(data_dir / "banlist.lock.json").imports["googlebot"]
    assert imported.fetched == "2026-12-06"
    assert len(imported.sha256) == 64
    assert imported.ranges == (parse_network("66.249.64.0/27"), parse_network("66.249.66.0/27"))


def test_collapses_and_sorts_the_import_ranges(data_dir: Path, fetch: Fetch) -> None:
    def adjacent(name: str, url: str, check: Check | None = None) -> Fetched:
        if name != "import-googlebot":
            return fetch(name, url, check)

        path = data_dir / "googlebot.json"
        path.write_text(
            '{"prefixes": [{"ipv6Prefix": "2001:db8::/33"}, {"ipv4Prefix": "66.249.66.32/27"},'
            ' {"ipv4Prefix": "66.249.66.0/27"}, {"ipv6Prefix": "2001:db8:8000::/33"}]}',
            encoding="utf-8",
        )

        return Fetched(path, "2026-12-06", "c" * 64)

    run(data_dir, adjacent)

    ranges = read_lock(data_dir / "banlist.lock.json").imports["googlebot"].ranges
    assert ranges == (parse_network("66.249.66.0/26"), parse_network("2001:db8::/32"))


def test_locks_the_asns_and_imports_of_a_disabled_rule(data_dir: Path, fetch: Fetch) -> None:
    rules = data_dir / "rules.toml"
    text = rules.read_text(encoding="utf-8")
    rules.write_text(
        text.replace('name = "googlebot"', 'name = "googlebot"\nenabled = false'), encoding="utf-8"
    )

    run(data_dir, fetch)

    lock = read_lock(data_dir / "banlist.lock.json")
    assert 15169 in lock.asns
    assert "googlebot" in lock.imports


def test_drops_the_asns_and_imports_no_rule_uses(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    rules = data_dir / "rules.toml"
    text = rules.read_text(encoding="utf-8").replace("match.ips = { asns = [15169] }\n", "")
    rules.write_text(
        text.replace(', asns = [15169], import = ["googlebot"]', "").split("[import.googlebot]")[0],
        encoding="utf-8",
    )

    run(data_dir, fetch)

    lock = read_lock(data_dir / "banlist.lock.json")
    assert lock.asns == {}
    assert lock.imports == {}
    assert output(capsys)[-3:-1] == ["AS15169: removed", "import googlebot: removed"]


def test_prints_a_line_for_each_new_asn_and_import(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    (data_dir / "banlist.lock.json").unlink()

    run(data_dir, fetch)

    assert output(capsys)[-3:] == [
        "AS15169: new, 1 ranges",
        "import googlebot: new, 2 ranges",
        "4 ranges, 4 changed",
    ]


def test_prints_the_range_counts_of_a_changed_asn_and_import(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    path = data_dir / "banlist.lock.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    data["asns"]["15169"] = []
    data["imports"]["googlebot"]["ranges"] = ["66.249.64.0/27"]
    path.write_text(json.dumps(data), encoding="utf-8")

    run(data_dir, fetch)

    assert output(capsys)[-3:] == [
        "AS15169: 0 -> 1 ranges",
        "import googlebot: 1 -> 2 ranges",
        "4 ranges, 4 changed",
    ]


def test_an_as_without_routes_is_an_error_and_leaves_the_lock(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    rules = data_dir / "rules.toml"
    rules.write_text(
        rules.read_text(encoding="utf-8").replace(
            'file = "googlebot-ips.txt", asns = [15169]',
            'file = "googlebot-ips.txt", asns = [15169, 65001]',
        ),
        encoding="utf-8",
    )
    before = (data_dir / "banlist.lock.json").read_bytes()

    code = run(data_dir, fetch)

    assert code == 1
    assert "AS65001 announces no routes" in capsys.readouterr().err
    assert (data_dir / "banlist.lock.json").read_bytes() == before


def test_checks_the_import_with_its_format(data_dir: Path, fetch: Fetch) -> None:
    checks: list[Check | None] = []

    def spy(name: str, url: str, check: Check | None = None) -> Fetched:
        if name == "import-googlebot":
            checks.append(check)

        return fetch(name, url, check)

    run(data_dir, spy)

    check = checks[0]
    assert check is not None
    with pytest.raises(SourceError, match="import-googlebot: the prefixes list is empty"):
        check(b'{"prefixes": []}')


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

    assert code == 0
    assert (data_dir / "banlist.lock.json").exists()
    assert output(capsys)[0].startswith("1.2.3.0/24: new -> ")


def test_applies_curated_asns(data_dir: Path, fetch: Fetch) -> None:
    (data_dir / "asns.toml").write_text(
        '[64500]\nkind = "isp"\nname = "Curated Name"\n', encoding="utf-8"
    )

    run(data_dir, fetch)

    info = read_lock(data_dir / "banlist.lock.json").ranges[parse_network("1.2.3.0/24")]
    assert info == RangeInfo(64500, "Curated Name", "US", "isp", 1, Service("EC2", "us-east-1", 1))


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
    assert v6 == RangeInfo(
        64496, "Example ISP", "DE", "isp", 1, Service("AzureStorage", "westeurope", 1)
    )
    assert v4 == RangeInfo(
        15169, "GOOGLE", "US", "content", 0, Service("Google Cloud", "us-central1", 0)
    )
