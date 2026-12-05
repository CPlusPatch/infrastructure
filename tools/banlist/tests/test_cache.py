import gzip
import hashlib
import os
import time
import urllib.error
import urllib.request
from functools import partial
from pathlib import Path

import pytest

from banlist.sources import SourceError, cache, ip2asn

DAY = 24 * 60 * 60


def downloads(monkeypatch: pytest.MonkeyPatch, data: bytes) -> list[str]:
    calls: list[str] = []

    def fake(url: str) -> bytes:
        calls.append(url)

        return data

    monkeypatch.setattr(cache, "_download", fake)

    return calls


def fails(monkeypatch: pytest.MonkeyPatch, error: Exception) -> None:
    def fake(_url: str) -> bytes:
        raise error

    monkeypatch.setattr(cache, "_download", fake)


def age(path: Path, seconds: float) -> None:
    then = time.time() - seconds
    os.utime(path, (then, then))


def test_downloads_into_the_cache_and_reports_the_stored_bytes(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    calls = downloads(monkeypatch, b"data")

    result = cache.fetch("source", "https://example.com/data", cache_dir=tmp_path / "cache")

    assert calls == ["https://example.com/data"]
    assert result.path.read_bytes() == b"data"
    assert result.sha256 == hashlib.sha256(b"data").hexdigest()
    assert len(result.fetched) == 10


def test_uses_a_fresh_copy_without_the_network(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    (tmp_path / "source").write_bytes(b"cached")
    age(tmp_path / "source", DAY - 60)
    calls = downloads(monkeypatch, b"new")

    result = cache.fetch("source", "https://example.com/data", cache_dir=tmp_path)

    assert calls == []
    assert result.path.read_bytes() == b"cached"


def test_downloads_again_when_the_copy_is_a_day_old(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    (tmp_path / "source").write_bytes(b"cached")
    age(tmp_path / "source", DAY + 60)
    downloads(monkeypatch, b"new")

    result = cache.fetch("source", "https://example.com/data", cache_dir=tmp_path)

    assert result.path.read_bytes() == b"new"


def test_reports_the_date_of_the_cached_copy(tmp_path: Path) -> None:
    (tmp_path / "source").write_bytes(b"cached")
    os.utime(tmp_path / "source", (1_700_000_000, 1_700_000_000))

    result = cache.fetch("source", "https://example.com/data", cache_dir=tmp_path)

    assert result.fetched == "2023-11-14"


def test_uses_a_stale_copy_with_a_warning_when_the_download_fails(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch, capsys: pytest.CaptureFixture[str]
) -> None:
    (tmp_path / "source").write_bytes(b"stale")
    age(tmp_path / "source", 3 * DAY + 60)
    fails(monkeypatch, urllib.error.URLError("offline"))

    result = cache.fetch("source", "https://example.com/data", cache_dir=tmp_path)

    assert result.path.read_bytes() == b"stale"
    error = capsys.readouterr().err
    assert error.startswith("warning: source: cannot download")
    assert "offline" in error
    assert "3 days ago" in error


def test_a_timeout_falls_back_to_the_stale_copy(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    (tmp_path / "source").write_bytes(b"stale")
    age(tmp_path / "source", 2 * DAY)
    fails(monkeypatch, TimeoutError("timed out"))

    assert (
        cache.fetch("source", "https://example.com/data", cache_dir=tmp_path).path.read_bytes()
        == b"stale"
    )


def test_a_failed_download_without_a_copy_is_an_error(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    fails(monkeypatch, urllib.error.URLError("offline"))

    with pytest.raises(SourceError, match=r"source: cannot download https://example\.com/data"):
        cache.fetch("source", "https://example.com/data", cache_dir=tmp_path)


def test_unzips_urls_ending_in_gz(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    class Response:
        def __enter__(self) -> "Response":
            return self

        def __exit__(self, *_: object) -> None:
            return None

        def read(self) -> bytes:
            return gzip.compress(b"plain")

    monkeypatch.setattr(urllib.request, "urlopen", lambda *_, **__: Response())

    result = cache.fetch("source", "https://example.com/data.tsv.gz", cache_dir=tmp_path)

    assert result.path.read_bytes() == b"plain"


def test_writes_without_leaving_temp_files(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    downloads(monkeypatch, b"data")

    cache.fetch("source", "https://example.com/data", cache_dir=tmp_path)

    assert [path.name for path in tmp_path.iterdir()] == ["source"]


def test_a_failed_write_keeps_the_old_copy_and_leaves_no_temp_file(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    (tmp_path / "source").write_bytes(b"old")
    age(tmp_path / "source", 2 * DAY)
    downloads(monkeypatch, b"new")

    def broken(_self: Path, _target: object) -> Path:
        raise OSError("disk full")

    monkeypatch.setattr(Path, "replace", broken)

    with pytest.raises(OSError, match="disk full"):
        cache.fetch("source", "https://example.com/data", cache_dir=tmp_path)

    assert [path.name for path in tmp_path.iterdir()] == ["source"]
    assert (tmp_path / "source").read_bytes() == b"old"


def test_default_directory_follows_xdg_cache_home(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setenv("XDG_CACHE_HOME", str(tmp_path))

    assert cache.default_cache_dir() == tmp_path / "banlist"


def test_a_download_that_fails_the_check_leaves_the_cached_copy_untouched(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch, capsys: pytest.CaptureFixture[str]
) -> None:
    (tmp_path / "source").write_bytes(b"1.2.3.0\t1.2.3.255\t1\tUS\tOld\n")
    age(tmp_path / "source", 2 * DAY)
    downloads(monkeypatch, b"<html>garbage</html>")

    result = cache.fetch(
        "source",
        "https://example.com/data",
        partial(ip2asn.parse_table, name="source"),
        cache_dir=tmp_path,
    )

    assert result.path.read_bytes() == b"1.2.3.0\t1.2.3.255\t1\tUS\tOld\n"
    assert [path.name for path in tmp_path.iterdir()] == ["source"]
    assert "source:1: invalid line" in capsys.readouterr().err


def test_a_download_that_fails_the_check_without_a_copy_is_an_error(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    downloads(monkeypatch, b"<html>garbage</html>")

    with pytest.raises(SourceError, match=r"source: cannot download .*invalid line"):
        cache.fetch(
            "source",
            "https://example.com/data",
            partial(ip2asn.parse_table, name="source"),
            cache_dir=tmp_path,
        )

    assert list(tmp_path.iterdir()) == []
