"""Command line entry point."""

import argparse
from pathlib import Path

from banlist.commands import check, render
from banlist.targets import TARGETS


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(prog="banlist")
    commands = parser.add_subparsers(dest="command", required=True)

    check_parser = commands.add_parser("check", help="validate a data directory")
    check_parser.add_argument("directory", type=Path, help="directory with rules.toml")

    render_parser = commands.add_parser("render", help="write the files for one target")
    render_parser.add_argument("target", choices=sorted(TARGETS))
    render_parser.add_argument("directory", type=Path, help="directory with rules.toml")
    render_parser.add_argument("--out", type=Path, required=True, help="directory to write to")
    render_parser.add_argument("--interface", help="network interface (nftables)")

    return parser


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)

    if args.command == "render":
        return render.run(args.target, args.directory, args.out, args.interface)

    return check.run(args.directory)
