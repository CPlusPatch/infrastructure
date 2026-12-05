"""asns.toml: curated kinds and names for AS numbers, which override the guesses."""

import tomllib
from collections.abc import Mapping
from dataclasses import dataclass
from pathlib import Path

from banlist.model import KINDS, Kind, is_kind
from banlist.validate import DataError, Problems, as_table, unknown_keys

ASNS_FILE = "asns.toml"


class AsnsError(DataError):
    """Invalid asns.toml content."""


@dataclass(frozen=True)
class Curated:
    kind: Kind
    name: str | None = None


def load_asns(directory: Path) -> Mapping[int, Curated]:
    """The curated ASes; a missing file is none."""
    path = directory / ASNS_FILE
    problems = Problems()

    try:
        raw = tomllib.loads(path.read_text(encoding="utf-8"))
    except FileNotFoundError:
        return {}
    except OSError as error:
        problems.add(path, f"cannot read file: {error.strerror}")
    except UnicodeDecodeError:
        problems.add(path, "not valid UTF-8")
    except tomllib.TOMLDecodeError as error:
        problems.add(path, f"invalid TOML: {error}")
    else:
        curated = _read(raw, path, problems)

        if not problems:
            return curated

    raise AsnsError(problems.unique())


def _read(raw: dict[str, object], path: Path, problems: Problems) -> dict[int, Curated]:
    curated: dict[int, Curated] = {}

    for key, value in raw.items():
        where = f"[{key}]"
        table = as_table(value)

        if not (key.isascii() and key.isdigit() and 0 < int(key) < 2**32):
            problems.add(path, f"{where}: the key must be a positive AS number")

            continue

        if table is None:
            problems.add(path, f"{where}: must be a table with kind and name")

            continue

        for extra in unknown_keys(table, {"kind", "name"}):
            problems.add(path, f'{where}: unknown key "{extra}"')

        kind, name = table.get("kind"), table.get("name")

        if not isinstance(kind, str) or not is_kind(kind):
            problems.add(path, f"{where}: kind must be one of {', '.join(KINDS)}")
        elif name is not None and not (isinstance(name, str) and name.strip()):
            problems.add(path, f"{where}: name must be a non-empty string")
        else:
            curated[int(key)] = Curated(kind, name)

    return curated
