"""A range's tag as text."""

from banlist.model import RangeInfo


def format_tag(info: RangeInfo | None) -> str:
    """Like `AS16509, Amazon.com, Inc, US, cloud (and 1 more)`."""
    if info is None:
        return "not routed"

    text = f"AS{info.asn}, {info.owner}, {info.country}, {info.kind}"

    return f"{text} (and {info.others} more)" if info.others else text
