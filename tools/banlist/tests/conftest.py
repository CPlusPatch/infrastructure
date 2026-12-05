import hashlib
import shutil
from pathlib import Path

import pytest

from banlist.sources.cache import Check, Fetch, Fetched

FIXTURES = Path(__file__).parent / "fixtures"


@pytest.fixture
def data_dir(tmp_path: Path) -> Path:
    """A copy of the valid fixture directory that a test can edit."""
    target = tmp_path / "data"
    shutil.copytree(FIXTURES / "ok", target)

    return target


@pytest.fixture
def fetch() -> Fetch:
    """A fetch that returns the fixture sources and never uses the network."""
    files = {
        "ip2asn-v4": "ip2asn-v4.tsv",
        "ip2asn-v6": "ip2asn-v6.tsv",
        "peeringdb": "peeringdb.json",
        "aws-ip-ranges": "aws-ip-ranges.json",
        "gcp-cloud": "gcp-cloud.json",
        "azure-download-page": "azure-download-page.html",
        "azure-service-tags": "azure-service-tags.json",
        "import-googlebot": "googlebot.json",
    }

    def fake(name: str, _url: str, _check: Check | None = None) -> Fetched:
        path = FIXTURES / "sources" / files[name]

        return Fetched(path, "2026-12-06", hashlib.sha256(path.read_bytes()).hexdigest())

    return fake
