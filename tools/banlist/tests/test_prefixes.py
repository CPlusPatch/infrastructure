import pytest

from banlist.ranges import parse_network
from banlist.sources import SourceError
from banlist.sources.prefixes import FORMATS, parse


def test_reads_ipv4_and_ipv6_prefixes() -> None:
    data = b'{"prefixes": [{"ipv4Prefix": "1.2.3.0/24"}, {"ipv6Prefix": "2001:db8::/32"}]}'

    networks = parse(data, "import-x")

    assert networks == (parse_network("1.2.3.0/24"), parse_network("2001:db8::/32"))


def test_ignores_the_other_top_level_keys() -> None:
    data = (
        b'{"synctoken": 1, "creationTime": "now", "notes": [],'
        b' "prefixes": [{"ipv4Prefix": "1.2.3.0/24"}]}'
    )

    assert parse(data, "import-x") == (parse_network("1.2.3.0/24"),)


def test_knows_the_prefixes_json_format() -> None:
    assert {"prefixes-json": parse} == FORMATS


@pytest.mark.parametrize(
    ("data", "message"),
    [
        (b"\xff", "import-x: not valid UTF-8"),
        (b"{", "import-x: invalid JSON"),
        (b"[]", "import-x: expected an object with a prefixes list"),
        (b'{"prefixes": {}}', "import-x: expected an object with a prefixes list"),
        (b'{"prefixes": []}', "import-x: the prefixes list is empty"),
        (b'{"prefixes": [5]}', "import-x: prefix 1 needs one"),
        (b'{"prefixes": [{}]}', "import-x: prefix 1 needs one"),
        (b'{"prefixes": [{"ipv4Prefix": 4}]}', "import-x: prefix 1 needs one"),
        (
            b'{"prefixes": [{"ipv4Prefix": "1.2.3.0/24", "ipv6Prefix": "::/0"}]}',
            "import-x: prefix 1 needs one",
        ),
        (
            b'{"prefixes": [{"ipv4Prefix": "1.2.3.0/24"}, {"ipv4Prefix": "1.2.3.4/24"}]}',
            "import-x: prefix 2: invalid network",
        ),
    ],
)
def test_rejects_invalid_content(data: bytes, message: str) -> None:
    with pytest.raises(SourceError, match=message):
        parse(data, "import-x")
