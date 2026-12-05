"""banlist show: prints every listed range with its tag from the lock file."""

from pathlib import Path

from banlist.classify.text import format_tag
from banlist.commands.errors import report_errors
from banlist.lock import LOCK_FILE, read_lock
from banlist.model import Network, Ruleset
from banlist.rules import load_rules

NOT_IN_LOCK = "not in the lock file"


def run(directory: Path) -> int:
    def action() -> int:
        ruleset = load_rules(directory)
        lock = read_lock(directory / LOCK_FILE)

        for network in listed_ranges(ruleset):
            text = format_tag(lock.ranges[network]) if network in lock.ranges else NOT_IN_LOCK
            print(f"{network} # {text}")

        return 0

    return report_errors(action)


def listed_ranges(ruleset: Ruleset) -> list[Network]:
    """The ranges of the IP list files in file order, without duplicates."""
    return list(dict.fromkeys(entry.value for file in ruleset.ip_files() for entry in file.entries))
