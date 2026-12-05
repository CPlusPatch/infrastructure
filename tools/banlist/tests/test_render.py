import json
from pathlib import Path

import pytest

from banlist.cli import main
from banlist.commands.render import render

EXPECTED = Path(__file__).parent / "fixtures" / "expected"


def replace_in_rules(directory: Path, old: str, new: str) -> None:
    path = directory / "rules.toml"
    text = path.read_text(encoding="utf-8")
    assert old in text
    path.write_text(text.replace(old, new), encoding="utf-8")


def edit_lock(directory: Path, section: str, key: str) -> None:
    path = directory / "banlist.lock.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    del data[section][key]
    path.write_text(json.dumps(data), encoding="utf-8")


def files_in(directory: Path) -> dict[str, str]:
    return {path.name: path.read_text(encoding="utf-8") for path in sorted(directory.iterdir())}


def rendered(
    target: str, directory: Path, interface: str | None = "enp1s0", out: Path = Path("/out")
) -> dict[str, str]:
    result = render(target, directory, interface, out)
    assert isinstance(result, dict)

    return result


def problems_of(
    target: str, directory: Path, interface: str | None = "enp1s0", out: Path = Path("/out")
) -> list[str]:
    result = render(target, directory, interface, out)
    assert isinstance(result, list)

    return [problem.report().removeprefix(f"{directory}/") for problem in result]


def test_renders_the_expected_nftables_file(data_dir: Path, tmp_path: Path) -> None:
    out = tmp_path / "out"

    code = main(["render", "nftables", str(data_dir), "--out", str(out), "--interface", "enp1s0"])

    assert code == 0
    assert files_in(out) == files_in(EXPECTED / "nftables")


def test_renders_the_expected_haproxy_nix_files(data_dir: Path, tmp_path: Path) -> None:
    out = tmp_path / "out" / "nested"

    code = main(["render", "haproxy-nix", str(data_dir), "--out", str(out)])

    assert code == 0
    assert files_in(out) == files_in(EXPECTED / "haproxy-nix")


def test_renders_the_expected_caddy_file(data_dir: Path, tmp_path: Path) -> None:
    out = tmp_path / "out"

    code = main(["render", "caddy", str(data_dir), "--out", str(out)])

    assert code == 0
    assert files_in(out) == files_in(EXPECTED / "caddy")


def test_nftables_prints_hosts_as_slash_32(data_dir: Path) -> None:
    (data_dir / "ips.txt").write_text("203.0.113.7\n", encoding="utf-8")

    content = rendered("nftables", data_dir)["banlist.nft"]

    assert "      203.0.113.7/32,\n" in content
    assert "scanners_ipv6" not in content


def test_nftables_without_rules_has_an_empty_chain(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "scanners"', 'name = "scanners"\ntargets = ["haproxy-nix"]')
    replace_in_rules(data_dir, 'name = "friends"', 'name = "friends"\nenabled = false')
    replace_in_rules(data_dir, 'action = "firewall-drop"', 'action = "silent-drop"')
    replace_in_rules(data_dir, "ports = [80, 443]\n", "")

    content = rendered("nftables", data_dir)["banlist.nft"]

    assert "set " not in content
    assert "counter" not in content
    assert content.endswith("policy accept;\n  }\n}\n")


def test_skips_a_rule_that_lists_other_targets(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "paths"', 'name = "paths"\ntargets = ["nftables"]')

    assert "paths.paths" not in rendered("haproxy-nix", data_dir)


def test_nftables_skips_a_disabled_rule(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "scanners"', 'name = "scanners"\nenabled = false')

    assert "scanners" not in rendered("nftables", data_dir)["banlist.nft"]


def test_caddy_skips_a_disabled_rule(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "paths"', 'name = "paths"\nenabled = false')

    assert "banlist-paths" not in rendered("caddy", data_dir)["banlist.caddy"]


def test_haproxy_without_allow_rules_has_no_allow_variable(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "friends"', 'name = "friends"\nenabled = false')

    files = rendered("haproxy", data_dir)

    assert "banlist_allow" not in files["frontend.cfg"]
    assert "friends" not in files["frontend.cfg"]


@pytest.mark.parametrize(
    ("target", "file"),
    [("nftables", "banlist.nft"), ("caddy", "banlist.caddy"), ("haproxy", "frontend.cfg")],
)
def test_a_disabled_allow_rule_disappears(data_dir: Path, target: str, file: str) -> None:
    replace_in_rules(data_dir, 'name = "friends"', 'name = "friends"\nenabled = false')

    content = rendered(target, data_dir)[file]

    assert "friends" not in content
    assert "FriendBot" not in content
    assert "banlist_allow" not in content
    assert "not {" not in content


def test_nftables_accepts_come_before_drops(data_dir: Path) -> None:
    lines = rendered("nftables", data_dir)["banlist.nft"].splitlines()

    verdicts = [line for line in lines if line.endswith((" accept", " drop"))]
    assert verdicts[0].endswith(" accept")
    assert [line.rsplit(" ", 1)[1] for line in verdicts] == sorted(
        (line.rsplit(" ", 1)[1] for line in verdicts), key=lambda word: word != "accept"
    )


def test_haproxy_nix_skips_firewall_drop(data_dir: Path) -> None:
    files = rendered("haproxy-nix", data_dir)

    assert not any(name.startswith("scanners.") for name in files)


def test_explicit_target_overrides_the_skipped_action(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "scanners"', 'name = "scanners"\ntargets = ["haproxy-nix"]')

    assert problems_of("haproxy-nix", data_dir) == [
        'rules.toml: error: rule "scanners": haproxy-nix can\'t do firewall-drop on ips'
    ]


def test_reports_an_unsupported_action_and_match(data_dir: Path) -> None:
    replace_in_rules(
        data_dir,
        'match.ips = { file = "ips.txt" }',
        'match.ips = { file = "ips.txt" }\nmatch.paths = { file = "paths.txt" }',
    )

    assert problems_of("nftables", data_dir) == [
        'rules.toml: error: rule "scanners": nftables can\'t do firewall-drop on ips, paths'
    ]


def test_reports_unsupported_unless_headers(data_dir: Path) -> None:
    replace_in_rules(
        data_dir,
        'match.ips = { file = "ips.txt" }',
        'match.ips = { file = "ips.txt" }\nunless.headers = [{ name = "X-Allow", value = "yes" }]',
    )

    assert problems_of("nftables", data_dir) == [
        'rules.toml: error: rule "scanners": '
        "nftables can't do firewall-drop on ips, unless.headers"
    ]


def test_reports_an_unknown_target_even_on_a_skipped_rule(data_dir: Path) -> None:
    replace_in_rules(
        data_dir, 'name = "paths"', 'name = "paths"\ntargets = ["haproxy-nix", "apache"]'
    )

    assert problems_of("nftables", data_dir) == [
        'rules.toml: error: rule "paths": unknown target "apache"'
    ]


def test_nftables_requires_an_interface(data_dir: Path) -> None:
    assert problems_of("nftables", data_dir, None) == [
        "rules.toml: error: nftables needs --interface"
    ]


def test_rejects_an_interface_that_could_break_the_ruleset(data_dir: Path) -> None:
    assert problems_of("nftables", data_dir, 'eth0" drop') == [
        'rules.toml: error: invalid interface "eth0" drop"'
    ]


def test_reports_a_missing_asn_in_the_lock_file(data_dir: Path) -> None:
    edit_lock(data_dir, "asns", "15169")

    assert problems_of("haproxy-nix", data_dir) == [
        'banlist.lock.json: error: rule "googlebot": AS15169 is missing from the lock file, '
        "run `banlist update`",
        'banlist.lock.json: error: rule "friends": AS15169 is missing from the lock file, '
        "run `banlist update`",
    ]


def test_reports_a_missing_import_in_the_lock_file(data_dir: Path) -> None:
    edit_lock(data_dir, "imports", "googlebot")

    assert problems_of("haproxy-nix", data_dir) == [
        'banlist.lock.json: error: rule "googlebot": import "googlebot" is missing from the '
        "lock file, run `banlist update`"
    ]


def test_ignores_the_lock_entries_of_unselected_rules(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "friends"', 'name = "friends"\nenabled = false')
    edit_lock(data_dir, "asns", "15169")

    assert "scanners_ipv4" in rendered("nftables", data_dir)["banlist.nft"]


def test_reports_invalid_data(data_dir: Path) -> None:
    (data_dir / "banlist.lock.json").unlink()
    replace_in_rules(data_dir, 'name = "paths"', 'name = "Paths"')

    assert problems_of("haproxy-nix", data_dir) == [
        'rules.toml: error: rule "Paths": name must match [a-z][a-z0-9-]*',
        "banlist.lock.json: error: cannot read file: No such file or directory",
    ]


def test_writes_nothing_and_exits_one_on_errors(
    data_dir: Path, tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    out = tmp_path / "out"
    edit_lock(data_dir, "asns", "15169")

    code = main(["render", "haproxy-nix", str(data_dir), "--out", str(out)])

    captured = capsys.readouterr()
    assert code == 1
    assert not out.exists()
    assert captured.out == ""
    assert 'error: rule "googlebot": AS15169 is missing' in captured.err


def test_reports_an_unwritable_output_directory(
    data_dir: Path, tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    out = tmp_path / "out"
    out.write_text("", encoding="utf-8")

    code = main(["render", "haproxy-nix", str(data_dir), "--out", str(out)])

    assert code == 1
    assert f"{out}: cannot write" in capsys.readouterr().err


def test_renders_the_expected_haproxy_files(data_dir: Path, tmp_path: Path) -> None:
    out = tmp_path / "out"

    code = main(["render", "haproxy", str(data_dir), "--out", str(out)])

    actual = {name: text.replace(str(out), "OUT") for name, text in files_in(out).items()}
    assert code == 0
    assert actual == files_in(EXPECTED / "haproxy")


def test_haproxy_rejects_an_unsafe_header_value(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'value = "discordapp.net"', 'value = "a b"')

    assert problems_of("haproxy", data_dir) == [
        'rules.toml: error: rule "cf-workers": unsafe header value "a b"'
    ]


def test_haproxy_rejects_an_unsafe_header_name(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "Cf-Worker", value = "*"', 'name = "Cf Worker", value = "*"')

    assert problems_of("haproxy", data_dir) == [
        'rules.toml: error: rule "cf-workers": invalid header name "Cf Worker"'
    ]


def test_haproxy_rejects_an_unsafe_out_path(data_dir: Path) -> None:
    assert problems_of("haproxy", data_dir, out=Path("/o ut")) == [
        'rules.toml: error: haproxy: --out "/o ut" must not contain whitespace or quotes'
    ]


def test_haproxy_without_a_robots_rule_has_no_robots_backend(data_dir: Path) -> None:
    replace_in_rules(data_dir, "robots = true\n", "")

    files = rendered("haproxy", data_dir)

    assert "robots" not in files["frontend.cfg"]
    assert "robots" not in files["backends.cfg"]
    assert "robots.txt" not in files


def test_haproxy_negates_the_unless_acls(data_dir: Path) -> None:
    files = rendered("haproxy", data_dir)

    line = (
        "use_backend banlist-cf-workers if banlist_cf_workers_header_1 !banlist_cf_workers_unless_1"
        " !{ var(txn.banlist_allow) -m bool }"
    )
    assert f"{line}\n" in files["frontend.cfg"]


def test_caddy_renders_firewall_drop_and_action_less_rules_as_matchers(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "paths"\naction = "silent-drop"\n', 'name = "paths"\n')

    content = rendered("caddy", data_dir)["banlist.caddy"]

    assert "@banlist-scanners {\n\tclient_ip 1.2.3.0/24\n" in content
    assert "@banlist-paths {\n\tpath_regexp" in content


def test_nftables_ignores_an_action_less_rule_for_caddy(data_dir: Path) -> None:
    replace_in_rules(
        data_dir,
        'name = "paths"\naction = "silent-drop"\n',
        'name = "paths"\ntargets = ["caddy"]\n',
    )

    assert "paths" not in rendered("nftables", data_dir)["banlist.nft"]


def test_nftables_ignores_a_disabled_action_less_rule(data_dir: Path) -> None:
    replace_in_rules(
        data_dir, 'name = "paths"\naction = "silent-drop"\n', 'name = "paths"\nenabled = false\n'
    )

    assert "paths" not in rendered("nftables", data_dir)["banlist.nft"]


def test_nftables_reports_an_action_less_rule_it_targets(data_dir: Path) -> None:
    replace_in_rules(
        data_dir,
        'name = "paths"\naction = "silent-drop"\n',
        'name = "paths"\ntargets = ["nftables"]\n',
    )

    assert problems_of("nftables", data_dir) == [
        'rules.toml: error: rule "paths": nftables needs an action'
    ]


def test_caddy_renders_an_allow_rule_as_a_plain_matcher(data_dir: Path) -> None:
    content = rendered("caddy", data_dir)["banlist.caddy"]

    assert "@banlist-friends {\n\tclient_ip 66.249.64.0/27\n" in content
    assert "not {" not in content
    assert "route" not in content
    assert "robots" not in content


def test_paths_match_case_insensitively(data_dir: Path) -> None:
    assert "path_regexp `(?i)^(?:" in rendered("caddy", data_dir)["banlist.caddy"]
    assert "path -m reg -i -f /out/paths.paths" in rendered("haproxy", data_dir)["frontend.cfg"]


@pytest.mark.parametrize("target", ["nftables", "haproxy", "haproxy-nix"])
def test_reports_a_rule_without_an_action(data_dir: Path, target: str) -> None:
    replace_in_rules(data_dir, 'name = "paths"\naction = "silent-drop"\n', 'name = "paths"\n')

    problems = problems_of(target, data_dir)

    assert f'rules.toml: error: rule "paths": {target} needs an action' in problems


def test_caddy_skips_a_rule_that_lists_other_targets(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "scanners"', 'name = "scanners"\ntargets = ["nftables"]')

    content = rendered("caddy", data_dir)["banlist.caddy"]

    assert "scanners" not in content


def test_caddy_without_rules_writes_only_the_header(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "scanners"', 'name = "scanners"\ntargets = ["nftables"]')

    for name in ("paths", "agents", "googlebot", "friends", "cf-workers"):
        replace_in_rules(data_dir, f'name = "{name}"', f'name = "{name}"\ntargets = ["nftables"]')

    assert rendered("caddy", data_dir)["banlist.caddy"] == (
        "# Generated by banlist render caddy, do not edit\n"
    )


def test_caddy_rejects_a_backtick_in_a_path(data_dir: Path) -> None:
    (data_dir / "paths.txt").write_text("/a`b\n", encoding="utf-8")

    assert problems_of("caddy", data_dir) == [
        'rules.toml: error: rule "paths": path "/a`b" contains a backtick'
    ]


def test_caddy_rejects_empty_ip_and_agent_lists(data_dir: Path) -> None:
    (data_dir / "ips.txt").write_text("", encoding="utf-8")
    (data_dir / "agents.txt").write_text("", encoding="utf-8")

    assert problems_of("caddy", data_dir) == [
        'rules.toml: error: rule "scanners": ips list is empty, Caddy would match everyone',
        'rules.toml: error: rule "agents": agents list is empty, Caddy would match everyone',
    ]


def test_caddy_rejects_a_backtick_in_an_agent(data_dir: Path) -> None:
    (data_dir / "agents.txt").write_text("Bad`Bot\n", encoding="utf-8")

    assert problems_of("caddy", data_dir) == [
        'rules.toml: error: rule "agents": agent "Bad`Bot" contains a backtick'
    ]


def test_caddy_rejects_a_backtick_in_a_header_value(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'value = "discordapp.net"', 'value = "a`b"')

    assert problems_of("caddy", data_dir) == [
        'rules.toml: error: rule "cf-workers": header value "a`b" contains a backtick'
    ]


def test_caddy_rejects_an_invalid_header_name(data_dir: Path) -> None:
    replace_in_rules(data_dir, 'name = "Cf-Worker", value = "*"', 'name = "Cf Worker", value = "*"')

    assert problems_of("caddy", data_dir) == [
        'rules.toml: error: rule "cf-workers": invalid header name "Cf Worker"'
    ]


def test_caddy_rejects_a_header_name_listed_twice(data_dir: Path) -> None:
    replace_in_rules(
        data_dir,
        'match.headers = [{ name = "Cf-Worker", value = "*" }]',
        'match.headers = [{ name = "Cf-Worker", value = "*" }, '
        '{ name = "cf-worker", value = "a" }]',
    )

    assert problems_of("caddy", data_dir) == [
        'rules.toml: error: rule "cf-workers": headers lists "cf-worker" twice, '
        "Caddy would match either value"
    ]


def test_caddy_rejects_an_unless_header_name_listed_twice(data_dir: Path) -> None:
    replace_in_rules(
        data_dir,
        'unless.headers = [{ name = "Cf-Worker", value = "discordapp.net" }]',
        'unless.headers = [{ name = "X-A", value = "a" }, { name = "X-A", value = "b" }]',
    )

    assert problems_of("caddy", data_dir) == [
        'rules.toml: error: rule "cf-workers": unless.headers lists "x-a" twice, '
        "Caddy would match either value"
    ]
