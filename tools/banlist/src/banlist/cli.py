"""Command line entry point."""

import argparse
import re
from pathlib import Path

from banlist.commands import asn, check, collapse, render, show, stats, tag, update
from banlist.targets import TARGETS


def _asn(text: str) -> int:
    found = re.fullmatch(r"(?:as)?(\d+)", text, re.IGNORECASE)

    if not found:
        msg = f'invalid AS number "{text}", expected 17621 or AS17621'
        raise argparse.ArgumentTypeError(msg)

    return int(found.group(1))


def _positive(text: str) -> int:
    try:
        number = int(text)
    except ValueError:
        number = 0

    if number < 1:
        msg = f'invalid count "{text}", expected a positive number'
        raise argparse.ArgumentTypeError(msg)

    return number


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

    show_parser = commands.add_parser("show", help="print every listed range with its tag")
    show_parser.add_argument("directory", type=Path, help="directory with rules.toml")

    stats_parser = commands.add_parser(
        "stats", help="count the listed ranges by kind, country and AS"
    )
    stats_parser.add_argument("directory", type=Path, help="directory with rules.toml")
    stats_parser.add_argument(
        "--top", type=_positive, default=10, metavar="N", help="rows to show for country and AS"
    )

    collapse_parser = commands.add_parser(
        "collapse", help="merge adjacent listed ranges with the same tag and update the lock file"
    )
    collapse_parser.add_argument("directory", type=Path, help="directory with rules.toml")

    asn_parser = commands.add_parser(
        "asn", help="show how much of an AS's routes are listed (uses the network)"
    )
    asn_parser.add_argument("directory", type=Path, help="directory with rules.toml")
    asn_parser.add_argument("asn", type=_asn, help="AS number, like 17621 or AS17621")

    return parser


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)

    if args.command == "render":
        return render.run(args.target, args.directory, args.out, args.interface)

    if args.command == "update":
        return update.run(args.directory)

    if args.command == "tag":
        return tag.run(args.ranges, args.data)

    if args.command == "show":
        return show.run(args.directory)

    if args.command == "stats":
        return stats.run(args.directory, args.top)

    if args.command == "collapse":
        return collapse.run(args.directory)

    if args.command == "asn":
        return asn.run(args.directory, args.asn)

    return check.run(args.directory)
