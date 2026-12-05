from pathlib import Path

import pytest

from banlist.cli import main
from banlist.commands.asn import run
from banlist.lock import LOCK_FILE, read_lock, write_lock
from banlist.model import ImportLock, Lock, Network
from banlist.ranges import parse_network
from banlist.sources.cache import Fetch


def lines(capsys: pytest.CaptureFixture[str]) -> list[str]:
    return capsys.readouterr().out.splitlines()


def test_a_listed_route_and_the_not_listed_ones(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    code = run(data_dir, 64500, fetch)

    assert code == 0
    assert lines(capsys) == [
        "1.2.0.0/23  not listed",
        "1.2.2.0/24  not listed",
        "1.2.3.0/25  listed",
        "AS64500 Example Hosting Inc: 1 of 3 routes listed, 0 partly; "
        "IPv4 14% of addresses listed; not banned by any rule",
    ]


def test_a_partly_listed_route(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    with (data_dir / "ips.txt").open("a", encoding="utf-8") as file:
        file.write("1.2.0.0/25\n")

    run(data_dir, 64500, fetch)

    out = lines(capsys)
    assert out[0] == "1.2.0.0/23  partly listed (25%)"
    assert out[-1].startswith("AS64500 Example Hosting Inc: 1 of 3 routes listed, 1 partly; ")


def test_a_tiny_share_is_at_least_one_percent(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    with (data_dir / "ips.txt").open("a", encoding="utf-8") as file:
        file.write("1.2.0.0/32\n")

    run(data_dir, 64500, fetch)

    assert lines(capsys)[0] == "1.2.0.0/23  partly listed (1%)"


def test_an_ipv6_only_as_shows_only_the_ipv6_part(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    code = run(data_dir, 64496, fetch)

    assert code == 0
    assert lines(capsys) == [
        "2001:db8::/33  listed",
        "AS64496 Example ISP: 1 of 1 routes listed, 0 partly; "
        "IPv6 100% of addresses listed; not banned by any rule",
    ]


def test_the_summary_names_the_rules_that_ban_the_as(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    rules = data_dir / "rules.toml"
    rules.write_text(
        rules.read_text(encoding="utf-8").replace("asns = [15169]", "asns = [15169, 64500]"),
        encoding="utf-8",
    )

    run(data_dir, 64500, fetch)

    assert lines(capsys)[-1].endswith('; banned by rule "googlebot"')


def test_ignores_disabled_rules(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    rules = data_dir / "rules.toml"
    rules.write_text(
        rules.read_text(encoding="utf-8")
        .replace("asns = [15169]", "asns = [15169, 64500]")
        .replace('name = "scanners"', 'name = "scanners"\nenabled = false')
        .replace('name = "googlebot"', 'name = "googlebot"\nenabled = false'),
        encoding="utf-8",
    )

    run(data_dir, 64500, fetch)

    out = lines(capsys)
    assert "1.2.3.0/25  not listed" in out
    assert out[-1].endswith("; not banned by any rule")


def test_an_allow_rule_does_not_ban_an_as(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    rules = data_dir / "rules.toml"
    rules.write_text(
        rules.read_text(encoding="utf-8").replace(
            "match.ips = { asns = [15169] }", "match.ips = { asns = [64500] }"
        ),
        encoding="utf-8",
    )

    run(data_dir, 64500, fetch)

    assert lines(capsys)[-1].endswith("; not banned by any rule")


def test_the_curated_name_wins(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    (data_dir / "asns.toml").write_text('[64500]\nkind = "isp"\nname = "Curated"\n', "utf-8")

    run(data_dir, 64500, fetch)

    assert lines(capsys)[-1].startswith("AS64500 Curated: ")


def test_an_as_without_routes_exits_with_one(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    code = run(data_dir, 64999, fetch)

    captured = capsys.readouterr()
    assert code == 1
    assert captured.out == ""
    assert captured.err == "error: AS64999 announces no routes\n"


@pytest.mark.parametrize("text", ["17621", "AS17621", "as17621", "As17621"])
def test_the_cli_accepts_an_optional_as_prefix(text: str, monkeypatch: pytest.MonkeyPatch) -> None:
    calls: list[tuple[Path, int]] = []

    def fake(directory: Path, asn: int) -> int:
        calls.append((directory, asn))

        return 0

    monkeypatch.setattr("banlist.commands.asn.run", fake)

    assert main(["asn", "dir", text]) == 0
    assert calls == [(Path("dir"), 17621)]


@pytest.mark.parametrize("text", ["ASX", "AS", "-5", "AS1.5", "17621x"])
def test_the_cli_rejects_other_values(text: str, capsys: pytest.CaptureFixture[str]) -> None:
    with pytest.raises(SystemExit) as exit_info:
        main(["asn", "dir", text])

    assert exit_info.value.code == 2
    assert "invalid AS number" in capsys.readouterr().err


def nets(*texts: str) -> tuple[Network, ...]:
    return tuple(parse_network(text) for text in texts)


def set_references(
    data_dir: Path,
    asns: dict[int, tuple[Network, ...]],
    imports: dict[str, tuple[Network, ...]],
) -> None:
    lock = read_lock(data_dir / LOCK_FILE)
    locked = {name: ImportLock("2026-12-05", "b" * 64, found) for name, found in imports.items()}
    write_lock(data_dir / LOCK_FILE, Lock(lock.sources, lock.ranges, asns, locked))


def test_routes_covered_by_a_referenced_as_or_import_are_listed(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    set_references(data_dir, {15169: nets("1.2.0.0/23")}, {"googlebot": nets("1.2.2.0/24")})

    run(data_dir, 64500, fetch)

    assert lines(capsys)[:3] == [
        "1.2.0.0/23  listed",
        "1.2.2.0/24  listed",
        "1.2.3.0/25  listed",
    ]


def test_an_as_or_import_no_rule_references_does_not_count(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    set_references(
        data_dir,
        {15169: nets("66.249.64.0/27"), 64999: nets("1.2.0.0/23")},
        {"googlebot": nets("66.249.64.0/27"), "other": nets("1.2.2.0/24")},
    )

    run(data_dir, 64500, fetch)

    assert lines(capsys)[:3] == [
        "1.2.0.0/23  not listed",
        "1.2.2.0/24  not listed",
        "1.2.3.0/25  listed",
    ]


def test_overlapping_coverage_never_passes_one_hundred_percent(
    data_dir: Path, fetch: Fetch, capsys: pytest.CaptureFixture[str]
) -> None:
    set_references(data_dir, {15169: nets("1.2.0.0/23")}, {"googlebot": nets("1.2.0.0/25")})
    with (data_dir / "ips.txt").open("a", encoding="utf-8") as file:
        file.write("1.2.0.0/25\n")

    run(data_dir, 64500, fetch)

    out = lines(capsys)
    assert out[0] == "1.2.0.0/23  listed"
    assert "IPv4 71% of addresses listed" in out[-1]
