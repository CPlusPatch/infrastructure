from pathlib import Path

import pytest

from banlist.classify.asns import AsnsError, Curated, load_asns


def problems_of(directory: Path, text: str) -> list[str]:
    (directory / "asns.toml").write_text(text, encoding="utf-8")

    with pytest.raises(AsnsError) as raised:
        load_asns(directory)

    return [str(problem).removeprefix(f"{directory}/") for problem in raised.value.problems]


def test_a_missing_file_is_empty(tmp_path: Path) -> None:
    assert load_asns(tmp_path) == {}


def test_reads_kinds_and_names(tmp_path: Path) -> None:
    (tmp_path / "asns.toml").write_text(
        '[17621]\nkind = "isp"\nname = "China Unicom Shanghai"\n\n[16509]\nkind = "cloud"\n',
        encoding="utf-8",
    )

    assert load_asns(tmp_path) == {
        17621: Curated("isp", "China Unicom Shanghai"),
        16509: Curated("cloud"),
    }


@pytest.mark.parametrize("key", ["abc", "0", "4294967296", "-5"])
def test_rejects_a_key_that_is_not_an_as_number(tmp_path: Path, key: str) -> None:
    assert problems_of(tmp_path, f'["{key}"]\nkind = "isp"\n') == [
        f"asns.toml: [{key}]: the key must be a positive AS number"
    ]


def test_rejects_an_unknown_kind(tmp_path: Path) -> None:
    [message] = problems_of(tmp_path, '[1]\nkind = "bank"\n')

    assert message.startswith("asns.toml: [1]: kind must be one of cloud, company")


def test_rejects_a_missing_kind(tmp_path: Path) -> None:
    [message] = problems_of(tmp_path, '[1]\nname = "Example"\n')

    assert "[1]: kind must be one of" in message


def test_rejects_other_keys(tmp_path: Path) -> None:
    assert problems_of(tmp_path, '[1]\nkind = "isp"\ncolour = "red"\n') == [
        'asns.toml: [1]: unknown key "colour"'
    ]


def test_rejects_an_empty_name(tmp_path: Path) -> None:
    assert problems_of(tmp_path, '[1]\nkind = "isp"\nname = " "\n') == [
        "asns.toml: [1]: name must be a non-empty string"
    ]


def test_rejects_a_value_that_is_not_a_table(tmp_path: Path) -> None:
    assert problems_of(tmp_path, "1 = 5\n") == [
        "asns.toml: [1]: must be a table with kind and name"
    ]


def test_rejects_invalid_toml(tmp_path: Path) -> None:
    [message] = problems_of(tmp_path, "[1\n")

    assert message.startswith("asns.toml: invalid TOML")
