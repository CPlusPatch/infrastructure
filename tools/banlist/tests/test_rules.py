from pathlib import Path

import pytest

from banlist.listfile import significant_lines
from banlist.rules import RulesError, load_rules


def edit(directory: Path, name: str, text: str) -> None:
    (directory / name).write_text(text, encoding="utf-8")


def problems_of(directory: Path) -> list[str]:
    with pytest.raises(RulesError) as raised:
        load_rules(directory)

    return [str(problem) for problem in raised.value.problems]


def replace_in_rules(directory: Path, old: str, new: str) -> None:
    path = directory / "rules.toml"
    text = path.read_text(encoding="utf-8")
    assert old in text
    path.write_text(text.replace(old, new), encoding="utf-8")


def test_skips_blank_lines_and_comments() -> None:
    text = "# header\n\n1.2.3.0/24  # note\n  # indented comment\n5.6.7.0/24\n"

    assert list(significant_lines(text)) == [(3, "1.2.3.0/24"), (5, "5.6.7.0/24")]


def test_loads_the_valid_fixture(data_dir: Path) -> None:
    ruleset = load_rules(data_dir)

    assert [rule.name for rule in ruleset.rules] == [
        "scanners",
        "paths",
        "agents",
        "googlebot",
        "friends",
        "cf-workers",
    ]
    assert [import_.name for import_ in ruleset.imports] == ["googlebot"]


def test_keeps_rule_fields(data_dir: Path) -> None:
    rules = {rule.name: rule for rule in load_rules(data_dir).rules}

    assert rules["scanners"].action == "firewall-drop"
    assert rules["scanners"].ports == (80, 443)
    assert rules["agents"].robots is True
    assert rules["googlebot"].match.ips is not None
    assert rules["googlebot"].match.ips.asns == (15169,)
    assert rules["googlebot"].match.ips.imports == ("googlebot",)
    assert rules["cf-workers"].unless_headers[0].value == "discordapp.net"
    assert rules["friends"].action == "allow"


def test_ignores_robots_on_allow(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "friends"\n', 'name = "friends"\nrobots = true\n')

    rules = {rule.name: rule for rule in load_rules(data_dir).rules}

    assert rules["friends"].robots is False


def test_reads_an_inline_agent_list(data_dir: Path) -> None:
    replace_in_rules(
        data_dir,
        'match.agents = { file = "friends-agents.txt" }',
        'match.agents = ["Pal", "Buddy"]',
    )

    rules = {rule.name: rule for rule in load_rules(data_dir).rules}

    agents = rules["friends"].match.agents
    assert agents is not None
    assert [entry.value for entry in agents.entries] == ["Pal", "Buddy"]
    assert agents.path == data_dir / "rules.toml"


def test_rejects_an_invalid_inline_path(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'match.paths = { file = "paths.txt" }', 'match.paths = ["admin"]')

    assert "must start with / or *" in problems_of(data_dir)[0]


@pytest.mark.parametrize("items", ['[""]', "[1]"])
def test_rejects_inline_entries_that_are_not_strings(data_dir: Path, items: str) -> None:
    replace_in_rules(data_dir, 'match.paths = { file = "paths.txt" }', f"match.paths = {items}")

    assert "entries must be non-empty strings" in problems_of(data_dir)[0]


def test_rejects_ports_with_allow(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "friends"\n', 'name = "friends"\nports = [80]\n')

    assert problems_of(data_dir) == [
        f'{data_dir / "rules.toml"}: rule "friends": ports is only allowed with firewall-drop'
    ]


def test_keeps_source_file_and_line_of_each_entry(data_dir: Path) -> None:
    ips = load_rules(data_dir).ip_files()[0]

    assert [(str(entry.value), entry.source.name, entry.line) for entry in ips.entries] == [
        ("1.2.3.0/24", "ips.txt", 2),
        ("2001:db8::/32", "ips.txt", 3),
    ]


def test_normalizes_bare_addresses(data_dir: Path) -> None:
    googlebot_ips = load_rules(data_dir).ip_files()[1]

    assert [str(entry.value) for entry in googlebot_ips.entries] == [
        "66.249.64.0/27",
        "203.0.113.7/32",
    ]


def test_rejects_host_bits_set(data_dir: Path) -> None:
    edit(data_dir, "ips.txt", "1.2.3.0/24\n1.2.3.4/24\n")

    problems = problems_of(data_dir)

    assert len(problems) == 1
    assert problems[0].startswith(f"{data_dir / 'ips.txt'}:2: invalid network")
    assert "host bits" in problems[0]


def test_rejects_path_without_leading_slash_or_star(data_dir: Path) -> None:
    edit(data_dir, "paths.txt", "/ok\nwp-login.php\n")

    problems = problems_of(data_dir)

    assert problems == [f'{data_dir / "paths.txt"}:2: path "wp-login.php" must start with / or *']


def test_rejects_firewall_drop_without_ports(data_dir: Path) -> None:
    replace_in_rules(data_dir, "ports = [80, 443]\n", "")

    problems = problems_of(data_dir)

    assert problems == [f'{data_dir / "rules.toml"}: rule "scanners": firewall-drop requires ports']


def test_rejects_ports_with_other_actions(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "paths"\n', 'name = "paths"\nports = [80]\n')

    problems = problems_of(data_dir)

    assert problems == [
        f'{data_dir / "rules.toml"}: rule "paths": ports is only allowed with firewall-drop'
    ]


@pytest.mark.parametrize("ports", ["[]", "[0]", "[65536]", '["80"]', "[true]"])
def test_rejects_invalid_ports(data_dir: Path, ports: str) -> None:
    replace_in_rules(data_dir, "ports = [80, 443]", f"ports = {ports}")

    assert len(problems_of(data_dir)) == 1


def test_rejects_a_port_listed_twice(data_dir: Path) -> None:
    replace_in_rules(data_dir, "ports = [80, 443]", "ports = [80, 443, 80]")

    problems = problems_of(data_dir)

    assert len(problems) == 1
    assert "port 80 is listed twice" in problems[0]


def test_rejects_fallback_as_an_unknown_key(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "paths"\n', 'name = "paths"\nfallback = "not-found"\n')

    problems = problems_of(data_dir)

    assert "unknown key" in problems[0]
    assert "fallback" in problems[0]


def test_accepts_a_rule_without_an_action(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "paths"\naction = "silent-drop"\n', 'name = "paths"\n')

    rules = {rule.name: rule for rule in load_rules(data_dir).rules}

    assert rules["paths"].action is None


def test_rejects_ports_without_an_action(data_dir: Path) -> None:
    replace_in_rules(
        data_dir, 'name = "paths"\naction = "silent-drop"\n', 'name = "paths"\nports = [80]\n'
    )

    problems = problems_of(data_dir)

    assert "ports is only allowed with firewall-drop" in problems[0]


def test_enabled_defaults_to_true(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "paths"\n', 'name = "paths"\nenabled = false\n')

    rules = {rule.name: rule.enabled for rule in load_rules(data_dir).rules}

    assert rules["paths"] is False
    assert rules["agents"] is True


def test_rejects_enabled_that_is_not_a_bool(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "paths"\n', 'name = "paths"\nenabled = "no"\n')

    problems = problems_of(data_dir)

    assert problems == [f'{data_dir / "rules.toml"}: rule "paths": enabled must be true or false']


def test_rejects_unknown_action(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'action = "not-found"', 'action = "explode"')

    assert "action must be" in problems_of(data_dir)[0]


def test_rejects_unknown_keys_at_every_level(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "paths"\n', 'name = "paths"\nbogus = 1\n')
    replace_in_rules(data_dir, 'url = "https', 'extra = "x"\nurl = "https')
    replace_in_rules(data_dir, '{ file = "ips.txt" }', '{ file = "ips.txt", nope = 1 }')

    problems = problems_of(data_dir)

    assert len(problems) == 3
    assert all("unknown key" in problem for problem in problems)


def test_rejects_import_that_is_not_defined(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'import = ["googlebot"]', 'import = ["bingbot"]')

    problems = problems_of(data_dir)

    assert len(problems) == 1
    assert 'import "bingbot" is not defined' in problems[0]


def test_rejects_import_without_url_and_format(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'format = "prefixes-json"', "")

    assert "format must be a non-empty string" in problems_of(data_dir)[0]


def test_rejects_an_unknown_import_format_naming_the_known_ones(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'format = "prefixes-json"', 'format = "google"')

    problems = problems_of(data_dir)

    assert len(problems) == 1
    assert 'unknown format "google", known formats: prefixes-json' in problems[0]


def test_rejects_duplicate_rule_names(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "paths"', 'name = "scanners"')

    assert "name is used by another rule" in problems_of(data_dir)[0]


@pytest.mark.parametrize("name", ["Scanners", "1st", "-dash", "snake_case", "dots.here", "a b"])
def test_rejects_invalid_rule_names(data_dir: Path, name: str) -> None:
    replace_in_rules(data_dir, 'name = "paths"', f'name = "{name}"')

    assert "name must match [a-z][a-z0-9-]*" in problems_of(data_dir)[0]


def test_rejects_rule_without_match_parts(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'match.paths = { file = "paths.txt" }', "match = {}")

    assert "match needs at least one" in problems_of(data_dir)[0]


def test_rejects_rule_without_match_table(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'match.paths = { file = "paths.txt" }', "")

    assert "match is required" in problems_of(data_dir)[0]


def test_rejects_missing_list_file(data_dir: Path) -> None:
    (data_dir / "agents.txt").unlink()

    problems = problems_of(data_dir)

    assert len(problems) == 1
    assert problems[0].startswith(f"{data_dir / 'agents.txt'}: ")
    assert "cannot read file" in problems[0]


def test_rejects_list_file_outside_the_data_directory(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'file = "paths.txt"', 'file = "../paths.txt"')

    assert "must stay inside the data directory" in problems_of(data_dir)[0]


def test_rejects_invalid_toml(data_dir: Path) -> None:
    edit(data_dir, "rules.toml", "[[rule\n")

    problems = problems_of(data_dir)

    assert len(problems) == 1
    assert "invalid TOML" in problems[0]


def test_rejects_missing_rules_file(tmp_path: Path) -> None:
    problems = problems_of(tmp_path)

    assert "cannot read file" in problems[0]


def test_collects_every_problem_in_one_error(data_dir: Path) -> None:
    edit(data_dir, "ips.txt", "1.2.3.4/24\nnot-an-ip\n")
    edit(data_dir, "paths.txt", "nope\n")
    replace_in_rules(data_dir, "ports = [80, 443]", "ports = [0]")
    replace_in_rules(data_dir, 'action = "not-found"', 'action = "explode"')

    problems = problems_of(data_dir)

    assert len(problems) == 5


def test_reports_non_utf8_rules_file(data_dir: Path) -> None:
    (data_dir / "rules.toml").write_bytes(b"\xff\xfe")

    assert problems_of(data_dir) == [f"{data_dir / 'rules.toml'}: not valid UTF-8"]


def test_reports_non_utf8_list_file(data_dir: Path) -> None:
    (data_dir / "paths.txt").write_bytes(b"/ok\n\xff\n")

    assert problems_of(data_dir) == [f"{data_dir / 'paths.txt'}: not valid UTF-8"]


def test_counts_lines_only_at_newlines() -> None:
    text = "# a\x0c note\r\n1.2.3.0/24\r\n"

    assert list(significant_lines(text)) == [(2, "1.2.3.0/24")]


def test_reports_the_editor_line_number_after_a_form_feed(data_dir: Path) -> None:
    edit(data_dir, "paths.txt", "/ok\n# page\x0cbreak\nbad\n")

    problems = problems_of(data_dir)

    assert problems == [f'{data_dir / "paths.txt"}:3: path "bad" must start with / or *']


def test_rejects_an_ips_match_with_only_empty_asns(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'match.ips = { file = "ips.txt" }', "match.ips = { asns = [] }")

    problems = problems_of(data_dir)

    assert problems == [
        f'{data_dir / "rules.toml"}: rule "scanners" match.ips: '
        "ips match needs a file, asns or import"
    ]


def test_reads_asns_from_a_list_file(data_dir: Path) -> None:
    edit(data_dir, "asns.txt", "AS17621 # China Unicom Shanghai\n13335\n")
    replace_in_rules(
        data_dir, 'match.ips = { file = "ips.txt" }', 'match.ips = { asns = { file = "asns.txt" } }'
    )

    rules = {rule.name: rule for rule in load_rules(data_dir).rules}

    assert rules["scanners"].match.ips is not None
    assert rules["scanners"].match.ips.asns == (17621, 13335)


def test_rejects_an_invalid_line_in_an_asn_file(data_dir: Path) -> None:
    edit(data_dir, "asns.txt", "ASX\n")
    replace_in_rules(
        data_dir, 'match.ips = { file = "ips.txt" }', 'match.ips = { asns = { file = "asns.txt" } }'
    )

    problems = problems_of(data_dir)

    assert problems == [
        f'{data_dir / "asns.txt"}:1: invalid AS number "ASX", expected 17621 or AS17621'
    ]
