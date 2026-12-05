"""The kind of network an AS is."""

import re
from collections.abc import Mapping

from banlist.classify.asns import Curated
from banlist.model import Kind, Origin

_IDC_NAME = re.compile(r"idc|data ?cent", re.IGNORECASE)
_MOBILE_NAME = re.compile(r"mobile|cellular|wireless|gprs|\bcmnet\b|telkomsel", re.IGNORECASE)
_HOSTING_NAME = re.compile(
    r"hosting|host\b|server|datacenter|vps|cloud|colo|dedicated", re.IGNORECASE
)
_PEERINGDB_KINDS: dict[str, Kind] = {
    "Cable/DSL/ISP": "isp",
    "NSP": "transit",
    "Content": "content",
    "Enterprise": "enterprise",
    "Educational/Research": "education",
    "Government": "government",
    "Non-Profit": "non-profit",
    "Network Services": "services",
}


def kind(origin: Origin, peeringdb: Mapping[int, str], curated: Mapping[int, Curated]) -> Kind:
    """Curated, then the name (IDC, mobile, hosting), then PeeringDB's type."""
    if origin.asn in curated:
        return curated[origin.asn].kind

    if _IDC_NAME.search(origin.name):
        return "hosting"

    if _MOBILE_NAME.search(origin.name):
        return "mobile"

    if _HOSTING_NAME.search(origin.name):
        return "hosting"

    return _PEERINGDB_KINDS.get(peeringdb.get(origin.asn, ""), "unknown")
