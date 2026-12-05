import shutil
from pathlib import Path

import pytest

FIXTURES = Path(__file__).parent / "fixtures"


@pytest.fixture
def data_dir(tmp_path: Path) -> Path:
    """A copy of the valid fixture directory that a test can edit."""
    target = tmp_path / "data"
    shutil.copytree(FIXTURES / "ok", target)

    return target
