"""Turns the errors a command can hit into stderr lines and an exit code."""

import sys
from collections.abc import Callable

from banlist.sources import SourceError
from banlist.validate import DataError


def report_errors(action: Callable[[], int]) -> int:
    """The action's exit code, or 1 after printing the error it raised."""
    try:
        return action()
    except DataError as error:
        for problem in error.problems:
            print(problem.report(), file=sys.stderr)
    except SourceError as error:
        print(f"error: {error}", file=sys.stderr)
    except OSError as error:
        if error.filename is None:
            print(f"error: {error}", file=sys.stderr)
        else:
            print(f"{error.filename}: {error.strerror}", file=sys.stderr)

    return 1
