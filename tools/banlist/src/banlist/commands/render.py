"""banlist render: writes the files a target needs from the rules and the lock file."""

import re
import sys
from collections.abc import Callable
from pathlib import Path

from banlist.lock import LOCK_FILE, read_lock
from banlist.model import Action, Fallback, Lock, Network, Rule
from banlist.ranges import collapse, sort_key
from banlist.rules import RULES_FILE, load_rules
from banlist.targets import TARGETS
from banlist.targets.base import Options, Selected, Target, match_kinds
from banlist.validate import DataError, Problem

_INTERFACE = re.compile(r"[A-Za-z0-9._:*-]{1,15}")


def run(target: str, directory: Path, out: Path, interface: str | None) -> int:
    result = render(target, directory, interface, out.resolve())

    if isinstance(result, list):
        for problem in result:
            print(problem.report(), file=sys.stderr)

        return 1

    try:
        out.mkdir(parents=True, exist_ok=True)

        for name, content in result.items():
            (out / name).write_text(content, encoding="utf-8")
    except OSError as error:
        print(f"{error.filename}: cannot write: {error.strerror}", file=sys.stderr)

        return 1

    return 0


def render(
    target_name: str, directory: Path, interface: str | None, out: Path
) -> dict[str, str] | list[Problem]:
    """The files by name, or every problem found."""
    target = TARGETS[target_name]
    problems: list[Problem] = []
    rules_path = directory / RULES_FILE

    if target.needs_interface and not interface:
        problems.append(Problem(rules_path, None, f"{target.name} needs --interface"))
    elif interface is not None and not _INTERFACE.fullmatch(interface):
        problems.append(Problem(rules_path, None, f'invalid interface "{interface}"'))

    ruleset = _load(lambda: load_rules(directory), problems)
    lock = _load(lambda: read_lock(directory / LOCK_FILE), problems)

    if ruleset is None or lock is None:
        return problems

    selected: list[Selected] = []

    for rule in ruleset.rules:
        problems.extend(
            Problem(rules_path, None, f'rule "{rule.name}": unknown target "{name}"')
            for name in rule.targets
            if name not in TARGETS
        )
        action = _select(target, rule, rules_path, problems)

        if action is not None:
            networks = _networks(rule, lock, directory / LOCK_FILE, problems)
            selected.append(Selected(rule, action, networks))

    options = Options(interface or "", out)

    if target.check is not None:
        problems.extend(
            Problem(rules_path, None, message) for message in target.check(selected, options)
        )

    if problems:
        return problems

    return target.render(selected, options)


def _load[T](load: Callable[[], T], problems: list[Problem]) -> T | None:
    try:
        return load()
    except DataError as error:
        problems.extend(error.problems)

        return None


def _select(
    target: Target, rule: Rule, rules_path: Path, problems: list[Problem]
) -> Action | Fallback | None:
    """The action the target enforces for the rule, or None if it doesn't handle the rule."""
    listed = target.name in rule.targets

    if (
        not rule.enabled
        or (rule.targets and not listed)
        or (rule.action in target.skipped and not listed)
    ):
        return None

    kinds = match_kinds(rule)
    actions: list[Action | Fallback] = [rule.action]

    if rule.fallback is not None:
        actions.append(rule.fallback)

    for action in actions:
        if all((kind, action) in target.supported for kind in kinds):
            return action

    message = f"{target.name} can't do {rule.action} on {', '.join(kinds)}"
    problems.append(Problem(rules_path, None, f'rule "{rule.name}": {message}'))

    return None


def _networks(
    rule: Rule, lock: Lock, lock_path: Path, problems: list[Problem]
) -> tuple[Network, ...]:
    match = rule.match.ips

    if match is None:
        return ()

    networks: list[Network] = [entry.value for entry in match.file.entries] if match.file else []

    for asn in match.asns:
        if asn in lock.asns:
            networks.extend(lock.asns[asn])
        else:
            message = f"AS{asn} is missing from the lock file, run `banlist update`"
            problems.append(Problem(lock_path, None, f'rule "{rule.name}": {message}'))

    for name in match.imports:
        if name in lock.imports:
            networks.extend(lock.imports[name].ranges)
        else:
            message = f'import "{name}" is missing from the lock file, run `banlist update`'
            problems.append(Problem(lock_path, None, f'rule "{rule.name}": {message}'))

    return tuple(sorted(collapse(networks), key=sort_key))
