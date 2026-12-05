"""Command line entry point."""

import argparse
from pathlib import Path

from banlist.commands import check, render, tag, update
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

    update_parser = commands.add_parser(
        "update", help="tag the listed ranges and rewrite the lock file (uses the network)"
    )
    update_parser.add_argument("directory", type=Path, help="directory with rules.toml")

    tag_parser = commands.add_parser("tag", help="print the AS, owner, country and kind of ranges")
    tag_parser.add_argument(
        "ranges", nargs="+", metavar="RANGE", help="address or range, - reads them from stdin"
    )
    tag_parser.add_argument("--data", type=Path, help="directory with asns.toml to apply")

    return parser


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)

    if args.command == "render":
        return render.run(args.target, args.directory, args.out, args.interface)

    if args.command == "update":
        return update.run(args.directory)

    if args.command == "tag":
        return tag.run(args.ranges, args.data)

    return check.run(args.directory)
