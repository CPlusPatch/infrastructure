"""Collecting problems while validating data read from files."""

from dataclasses import dataclass
from pathlib import Path
from typing import Literal, TypeIs


@dataclass(frozen=True)
class Problem:
    path: Path
    line: int | None
    message: str
    severity: Literal["error", "warning"] = "error"

    @property
    def _location(self) -> str:
        return str(self.path) if self.line is None else f"{self.path}:{self.line}"

    def __str__(self) -> str:
        return f"{self._location}: {self.message}"

    def report(self) -> str:
        """Like str, with the severity before the message."""
        return f"{self._location}: {self.severity}: {self.message}"


class DataError(Exception):
    """Invalid file content, with every problem found."""

    def __init__(self, problems: list[Problem]) -> None:
        super().__init__("\n".join(str(problem) for problem in problems))
        self.problems = problems


class Problems:
    def __init__(self) -> None:
        self.items: list[Problem] = []

    def __len__(self) -> int:
        return len(self.items)

    def add(self, path: Path, message: str, line: int | None = None) -> None:
        self.items.append(Problem(path, line, message))

    def unique(self) -> list[Problem]:
        return list(dict.fromkeys(self.items))


def as_table(value: object) -> dict[str, object] | None:
    if not isinstance(value, dict):
        return None

    return {str(key): item for key, item in value.items()}


def as_list(value: object) -> list[object] | None:
    if not isinstance(value, list):
        return None

    return list(value)


def is_int(value: object) -> TypeIs[int]:
    return isinstance(value, int) and not isinstance(value, bool)


def unknown_keys(table: dict[str, object], allowed: set[str]) -> list[str]:
    return sorted(table.keys() - allowed)
