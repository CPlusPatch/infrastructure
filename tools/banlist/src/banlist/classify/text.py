"""A range's tag as text."""

from banlist.model import RangeInfo


def format_tag(info: RangeInfo | None) -> str:
    """Like `AS16509, Amazon.com, Inc, US, cloud (and 1 more), EC2 us-east-1 (and 3 more)`.

    The service, its region and each "and N more" are left out when there's none.
    """
    if info is None:
        return "not routed"

    text = f"AS{info.asn}, {info.owner}, {info.country}, {info.kind}"

    if info.others:
        text += f" (and {info.others} more)"

    if info.service:
        text += f", {info.service.name}"

        if info.service.region:
            text += f" {info.service.region}"

        if info.service.others:
            text += f" (and {info.service.others} more)"

    return text
