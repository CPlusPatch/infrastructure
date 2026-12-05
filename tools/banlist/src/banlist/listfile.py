"""Reads list files: one entry per line, blank lines and # comments ignored."""

import re
from collections.abc import Callable, Iterator
from pathlib import Path

from banlist.model import Entry, ListFile, Network
from banlist.ranges import parse_network
from banlist.validate import Problems

_TRAILING_COMMENT = re.compile(r"\s+#.*$")


def significant_lines(text: str) -> Iterator[tuple[int, str]]:
    """Yield (line number, entry) for each line that isn't blank or a comment."""
    for number, raw in enumerate(text.split("\n"), start=1):
        line = _TRAILING_COMMENT.sub("", raw.removesuffix("\r").strip())

        if line and not line.startswith("#"):
            yield number, line


def parse_path(text: str) -> str:
    if not text.startswith(("/", "*")):
        msg = f'path "{text}" must start with / or *'
        raise ValueError(msg)

    return text


def parse_asn(text: str) -> int:
    found = re.fullmatch(r"(?:AS)?(\d+)", text, re.IGNORECASE)

    if not found or not 0 < int(found.group(1)) < 2**32:
        msg = f'invalid AS number "{text}", expected 17621 or AS17621'
        raise ValueError(msg)

    return int(found.group(1))


def parse_ip(text: str) -> Network:
    try:
        return parse_network(text)
    except ValueError as error:
        msg = f'invalid network "{text}": {error}'
        raise ValueError(msg) from error


def read_list_file[T](
    path: Path,
    parse: Callable[[str], T],
    where: str,
    file_problems: Problems,
    line_problems: Problems,
) -> ListFile[T] | None:
    """Parse every entry; unreadable files and invalid lines are added to the problems."""
    try:
        text = path.read_text(encoding="utf-8")
    except OSError as error:
        file_problems.add(path, f"{where}: cannot read file: {error.strerror}")

        return None
    except UnicodeDecodeError:
        file_problems.add(path, "not valid UTF-8")

        return None

    entries: list[Entry[T]] = []

    for number, line in significant_lines(text):
        try:
            entries.append(Entry(parse(line), path, number))
        except ValueError as error:
            line_problems.add(path, str(error), number)

    return ListFile(path, tuple(entries))
