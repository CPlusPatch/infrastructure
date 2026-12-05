"""banlist tag: prints the tag of each given range."""

import sys
from ipaddress import ip_network
from pathlib import Path

from banlist.classify import tag
from banlist.classify.asns import load_asns
from banlist.classify.text import format_tag
from banlist.commands.errors import report_errors
from banlist.model import Network
from banlist.sources.cache import Fetch
from banlist.sources.cache import fetch as cached_fetch
from banlist.sources.load import load_sources


def run(ranges: list[str], data: Path | None, fetch: Fetch = cached_fetch) -> int:
    try:
        networks = parse_ranges(_words(ranges))
    except ValueError as error:
        print(f"error: {error}", file=sys.stderr)

        return 2

    def action() -> int:
        curated = load_asns(data) if data else {}
        sources = load_sources(fetch)

        for network in networks:
            found = sources.origins(network)
            service = sources.services.lookup(network)
            print(f"{network} # {format_tag(tag(found, sources.peeringdb, curated, service))}")

        return 0

    return report_errors(action)


def parse_ranges(words: list[str]) -> list[Network]:
    """Normalized ranges, in order and without duplicates. Raises ValueError on an invalid one."""
    networks: list[Network] = []

    for word in words:
        try:
            networks.append(ip_network(word, strict=False))
        except ValueError as error:
            msg = f'invalid range "{word}": {error}'
            raise ValueError(msg) from error

    return list(dict.fromkeys(networks))


def _words(arguments: list[str]) -> list[str]:
    """The arguments, with - replaced by the lines of stdin without comments and blanks."""
    words: list[str] = []

    for argument in arguments:
        if argument != "-":
            words.append(argument)

            continue

        for line in sys.stdin:
            word = line.split("#", 1)[0].strip()

            if word:
                words.append(word)

    return words
