"""Command line entry point."""

import argparse
from pathlib import Path

from banlist.commands import check


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(prog="banlist")
    commands = parser.add_subparsers(dest="command", required=True)

    check_parser = commands.add_parser("check", help="validate a data directory")
    check_parser.add_argument("directory", type=Path, help="directory with rules.toml")

    return parser


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)

    return check.run(args.directory)
