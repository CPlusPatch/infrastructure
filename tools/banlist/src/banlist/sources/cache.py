"""A download cache: a copy younger than 24 hours is used without the network."""

import gzip
import hashlib
import os
import sys
import time
import urllib.request
import zlib
from collections.abc import Callable
from dataclasses import dataclass
from datetime import UTC, datetime
from http.client import HTTPException
from pathlib import Path
from typing import Protocol

from banlist.atomic import write_atomic
from banlist.sources import SourceError

MAX_AGE = 24 * 60 * 60
_DOWNLOAD_ERRORS = (OSError, HTTPException, EOFError, zlib.error)


@dataclass(frozen=True)
class Fetched:
    path: Path
    fetched: str
    sha256: str


type Check = Callable[[bytes], object]


class Fetch(Protocol):
    def __call__(self, name: str, url: str, check: Check | None = None, /) -> Fetched: ...


def default_cache_dir() -> Path:
    base = os.environ.get("XDG_CACHE_HOME") or str(Path.home() / ".cache")

    return Path(base) / "banlist"


def fetch(
    name: str, url: str, check: Check | None = None, *, cache_dir: Path | None = None
) -> Fetched:
    """The cached file for the source, downloaded again when older than 24 hours.

    The check raises SourceError for a download that can't be read; it counts as a failed download.
    """
    directory = cache_dir or default_cache_dir()
    path = directory / name
    age = _age(path)

    if age is not None and age < MAX_AGE:
        return _fetched(path)

    try:
        data = _download(url)

        if check:
            check(data)
    except (*_DOWNLOAD_ERRORS, SourceError) as error:
        if age is None:
            msg = f"{name}: cannot download {url}: {error}"
            raise SourceError(msg) from error

        print(
            f"warning: {name}: cannot download {url}: {error}; "
            f"using the copy from {int(age // MAX_AGE)} days ago",
            file=sys.stderr,
        )

        return _fetched(path)

    directory.mkdir(parents=True, exist_ok=True)
    write_atomic(path, data)

    return _fetched(path)


def _download(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": "banlist"})

    with urllib.request.urlopen(request, timeout=300) as response:
        data: bytes = response.read()

    return gzip.decompress(data) if url.endswith(".gz") else data


def _age(path: Path) -> float | None:
    try:
        return time.time() - path.stat().st_mtime
    except FileNotFoundError:
        return None


def _fetched(path: Path) -> Fetched:
    date = datetime.fromtimestamp(path.stat().st_mtime, UTC).date().isoformat()

    return Fetched(path, date, hashlib.sha256(path.read_bytes()).hexdigest())
