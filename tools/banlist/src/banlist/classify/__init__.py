"""Tags a range with the AS that announces most of it."""

from collections import Counter
from collections.abc import Mapping

from banlist.classify.asns import Curated
from banlist.classify.kind import kind
from banlist.classify.owner import owner
from banlist.model import Origin, RangeInfo, Service


def tag(
    found: Counter[Origin],
    peeringdb: Mapping[int, str],
    curated: Mapping[int, Curated],
    service: Service | None = None,
) -> RangeInfo | None:
    """None if nothing announces the range, else its main origin and how many others there are."""
    if not found:
        return None

    origin = found.most_common(1)[0][0]
    others = len({item.asn for item in found} - {origin.asn})
    name = curated[origin.asn].name if origin.asn in curated else None

    return RangeInfo(
        origin.asn,
        name or owner(origin.name),
        origin.country,
        kind(origin, peeringdb, curated),
        others,
        service,
    )
