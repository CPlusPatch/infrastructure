"""The owner of an AS from its registry name."""

import re

# Chinese registry entries often give an address or a city instead of a company name
_OWNER_IS_HANDLE = re.compile(
    r"^No\.|Road|Street|Avenue|Building|Province|^[A-Z][a-z]+$|^China (Telecom|Unicom)"
)
_RIPE_HANDLE = re.compile(r"^[A-Z0-9]+(-[A-Z0-9]+)* (?=\S)")


def owner(name: str) -> str:
    handle, label = name.split(" - ", 1) if " - " in name else ("", name)

    if handle and _OWNER_IS_HANDLE.search(label):
        label = handle

    if not handle:
        label = _RIPE_HANDLE.sub("", label)

    return re.sub(r"\s+", " ", label).strip().rstrip(".,")
