import json
from pathlib import Path

import pytest

from banlist.cli import main
from banlist.commands.check import check
from banlist.validate import Problem


def edit(directory: Path, name: str, text: str) -> None:
    (directory / name).write_text(text, encoding="utf-8")


def messages(directory: Path, severity: str) -> list[str]:
    return [
        finding.report().removeprefix(f"{directory}/")
        for finding in check(directory)
        if finding.severity == severity
    ]


def edit_lock(directory: Path, change: dict[str, object]) -> None:
    path = directory / "banlist.lock.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    data["ranges"].update(change)
    path.write_text(json.dumps(data), encoding="utf-8")


def replace_in_rules(directory: Path, old: str, new: str) -> None:
    path = directory / "rules.toml"
    path.write_text(path.read_text(encoding="utf-8").replace(old, new), encoding="utf-8")


def remove_lock_range(directory: Path, network: str) -> None:
    path = directory / "banlist.lock.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    del data["ranges"][network]
    path.write_text(json.dumps(data), encoding="utf-8")


def test_accepts_the_valid_fixture(data_dir: Path) -> None:
    assert check(data_dir) == []


def test_exits_zero_and_prints_nothing_for_valid_data(
    data_dir: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    code = main(["check", str(data_dir)])

    assert code == 0
    assert capsys.readouterr().err == ""


def test_exits_one_and_prints_errors_to_stderr(
    data_dir: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    edit(data_dir, "ips.txt", "1.2.3.0/24\n1.2.3.0/24\n")

    code = main(["check", str(data_dir)])

    captured = capsys.readouterr()
    assert code == 1
    assert captured.out == ""
    assert (
        f"{data_dir / 'ips.txt'}:2: error: duplicate entry 1.2.3.0/24 (first at line 1)"
        in captured.err
    )


def test_exits_zero_when_there_are_only_warnings(
    data_dir: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    edit_lock(data_dir, {"1.2.3.0/24": None})

    code = main(["check", str(data_dir)])

    assert code == 0
    assert "warning" in capsys.readouterr().err


def test_reports_invalid_rules(data_dir: Path) -> None:
    edit(data_dir, "ips.txt", "1.2.3.4/24\n")

    errors = messages(data_dir, "error")

    assert len(errors) == 1
    assert errors[0].startswith("ips.txt:1: error: invalid network")


def test_reports_invalid_lock(data_dir: Path) -> None:
    edit(data_dir, "banlist.lock.json", "[]")

    assert messages(data_dir, "error") == ["banlist.lock.json: error: lock: must be a JSON object"]


def test_reports_missing_lock_file(data_dir: Path) -> None:
    (data_dir / "banlist.lock.json").unlink()

    assert messages(data_dir, "error") == ["banlist.lock.json: error: missing lock file"]


def test_reports_rules_and_lock_errors_together(data_dir: Path) -> None:
    edit(data_dir, "paths.txt", "nope\n")
    edit(data_dir, "banlist.lock.json", "{")

    errors = messages(data_dir, "error")

    assert len(errors) == 2


def test_reports_duplicate_ips_after_normalization(data_dir: Path) -> None:
    edit(data_dir, "googlebot-ips.txt", "203.0.113.7\n203.0.113.7/32\n")
    edit_lock(data_dir, {})

    errors = messages(data_dir, "error")

    assert errors == [
        "googlebot-ips.txt:2: error: duplicate entry 203.0.113.7/32 (first at line 1)",
    ]


def test_reports_duplicate_agents_case_insensitively(data_dir: Path) -> None:
    edit(data_dir, "agents.txt", "BadBot\nbadbot\n")

    errors = messages(data_dir, "error")

    assert errors == ["agents.txt:2: error: duplicate entry badbot (first at line 1)"]


def test_reports_duplicates_in_an_inline_list(data_dir: Path) -> None:
    rules = data_dir / "rules.toml"
    text = rules.read_text(encoding="utf-8")
    old = 'match.agents = { file = "friends-agents.txt" }'
    rules.write_text(text.replace(old, 'match.agents = ["Pal", "pal"]'), encoding="utf-8")

    errors = messages(data_dir, "error")

    assert errors == ["rules.toml: error: duplicate entry pal in an inline list"]


def test_treats_paths_as_case_sensitive(data_dir: Path) -> None:
    edit(data_dir, "paths.txt", "/Admin\n/admin\n")

    assert messages(data_dir, "error") == []


def test_reports_duplicate_paths(data_dir: Path) -> None:
    edit(data_dir, "paths.txt", "/a\n/b\n/a\n")

    assert messages(data_dir, "error") == [
        "paths.txt:3: error: duplicate entry /a (first at line 1)"
    ]


def test_reports_every_repeat_of_a_duplicate_ip(data_dir: Path) -> None:
    edit(data_dir, "ips.txt", "1.2.3.0/24\n5.6.7.0/24\n1.2.3.0/24\n1.2.3.0/24\n")

    errors = messages(data_dir, "error")

    assert "ips.txt:3: error: duplicate entry 1.2.3.0/24 (first at line 1)" in errors
    assert "ips.txt:4: error: duplicate entry 1.2.3.0/24 (first at line 1)" in errors


def test_reports_overlapping_ranges_in_one_file(data_dir: Path) -> None:
    edit(data_dir, "ips.txt", "1.2.3.0/24\n1.2.0.0/16\n2001:db8::/32\n")
    edit_lock(data_dir, {"1.2.0.0/16": None})

    errors = messages(data_dir, "error")

    assert errors == ["ips.txt:1: error: 1.2.3.0/24 overlaps 1.2.0.0/16 (line 2)"]


def test_allows_overlaps_between_different_files(data_dir: Path) -> None:
    edit(data_dir, "googlebot-ips.txt", "1.2.3.0/25\n")
    edit_lock(data_dir, {"1.2.3.0/25": None})

    assert messages(data_dir, "error") == []


def test_reports_a_shared_file_once(data_dir: Path) -> None:
    rules = (data_dir / "rules.toml").read_text(encoding="utf-8")
    edit(data_dir, "rules.toml", rules.replace('file = "googlebot-ips.txt"', 'file = "ips.txt"'))
    edit(data_dir, "ips.txt", "1.2.3.0/24\n1.2.3.0/24\n")

    errors = messages(data_dir, "error")

    assert len(errors) == 1


def test_reports_listed_ranges_missing_from_the_lock(data_dir: Path) -> None:
    edit(data_dir, "ips.txt", "1.2.3.0/24\n9.9.9.0/24\n")

    errors = messages(data_dir, "error")

    assert errors == ["ips.txt:2: error: 9.9.9.0/24 is missing from the lock file"]


def test_reports_every_error_instead_of_stopping_at_the_first(data_dir: Path) -> None:
    edit(data_dir, "ips.txt", "1.2.3.0/24\n1.2.3.0/24\n9.9.9.0/24\n")
    edit(data_dir, "agents.txt", "a\nA\n")

    errors = messages(data_dir, "error")

    assert len(errors) == 3


def test_warns_about_unrouted_ranges_with_a_summary(data_dir: Path) -> None:
    edit_lock(data_dir, {"1.2.3.0/24": None, "2001:db8::/32": None})

    warnings = messages(data_dir, "warning")

    assert warnings == [
        "banlist.lock.json: warning: 2 listed ranges are not routed",
        "ips.txt:2: warning: 1.2.3.0/24 is not routed",
        "ips.txt:3: warning: 2001:db8::/32 is not routed",
    ]


def test_warns_about_lock_ranges_not_listed_in_any_file(data_dir: Path) -> None:
    edit_lock(data_dir, {"8.8.8.0/24": None})

    warnings = messages(data_dir, "warning")

    assert warnings == ["banlist.lock.json: warning: 8.8.8.0/24 is not listed in any file"]


def test_does_not_warn_about_ranges_removed_from_the_lock_and_files(data_dir: Path) -> None:
    edit(data_dir, "ips.txt", "1.2.3.0/24\n")
    remove_lock_range(data_dir, "2001:db8::/32")

    assert check(data_dir) == []


def test_reports_a_rule_asn_missing_from_the_lock(data_dir: Path) -> None:
    replace_in_rules(
        data_dir,
        'file = "googlebot-ips.txt", asns = [15169]',
        'file = "googlebot-ips.txt", asns = [15169, 64496]',
    )

    errors = messages(data_dir, "error")

    assert errors == [
        'banlist.lock.json: error: rule "googlebot": AS64496 is missing from the lock file, '
        "run `banlist update`"
    ]


def test_reports_a_rule_import_missing_from_the_lock(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'import = ["googlebot"]', 'import = ["googlebot", "bing"]')
    replace_in_rules(
        data_dir,
        "[import.googlebot]",
        '[import.bing]\nurl = "u"\nformat = "prefixes-json"\n\n[import.googlebot]',
    )

    errors = messages(data_dir, "error")

    assert errors == [
        'banlist.lock.json: error: rule "googlebot": import "bing" is missing from the lock file, '
        "run `banlist update`"
    ]


def test_warns_about_lock_asns_and_imports_no_rule_uses(data_dir: Path) -> None:
    replace_in_rules(data_dir, ', asns = [15169], import = ["googlebot"]', "")
    replace_in_rules(data_dir, "match.ips = { asns = [15169] }\n", "")

    warnings = messages(data_dir, "warning")

    assert warnings == [
        "banlist.lock.json: warning: AS15169 is not used by any rule",
        'banlist.lock.json: warning: import "googlebot" is not used by any rule',
    ]


def test_a_disabled_rule_still_uses_its_asns_and_imports(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "googlebot"', 'name = "googlebot"\nenabled = false')

    assert messages(data_dir, "warning") == []


def test_formats_findings_without_a_line() -> None:
    finding = Problem(Path("lock.json"), None, "message", "warning")

    assert finding.report() == "lock.json: warning: message"


def test_reports_duplicates_alongside_invalid_lines(data_dir: Path) -> None:
    edit(data_dir, "ips.txt", "1.2.3.0/24\n1.2.3.0/24\nbad\n")

    errors = messages(data_dir, "error")

    assert "ips.txt:2: error: duplicate entry 1.2.3.0/24 (first at line 1)" in errors
    assert any(error.startswith("ips.txt:3: error: invalid network") for error in errors)


def test_skips_lock_cross_checks_when_the_rules_are_invalid(data_dir: Path) -> None:
    replace_in_rules(data_dir, "ports = [80, 443]\n", "")
    edit(data_dir, "ips.txt", "9.9.9.0/24\n")

    errors = messages(data_dir, "error")

    assert errors == ['rules.toml: error: rule "scanners": firewall-drop requires ports']


def test_reports_asns_toml_problems_as_errors(data_dir: Path) -> None:
    edit(data_dir, "asns.toml", '[abc]\nkind = "isp"\n\n[1]\nkind = "bank"\n')

    errors = messages(data_dir, "error")

    assert errors[0] == "asns.toml: error: [abc]: the key must be a positive AS number"
    assert len(errors) == 2


def test_accepts_a_valid_asns_toml(data_dir: Path) -> None:
    edit(data_dir, "asns.toml", '[1]\nkind = "isp"\nname = "Example"\n')

    assert check(data_dir) == []
