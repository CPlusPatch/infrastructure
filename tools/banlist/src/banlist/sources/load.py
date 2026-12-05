"""Fetches and reads all three sources once."""

from collections import Counter
from dataclasses import dataclass
from functools import partial

from banlist.model import Network, Origin, Source
from banlist.sources import ip2asn, peeringdb
from banlist.sources.cache import Fetch


@dataclass(frozen=True)
class Sources:
    tables: dict[int, ip2asn.Table]
    peeringdb: dict[int, str]
    locked: dict[str, Source]

    def origins(self, network: Network) -> Counter[Origin]:
        return ip2asn.origins(self.tables[network.version], network)


def load_sources(fetch: Fetch) -> Sources:
    tables: dict[int, ip2asn.Table] = {}
    locked: dict[str, Source] = {}

    for version, (name, url) in ip2asn.SOURCES.items():
        fetched = fetch(name, url, partial(ip2asn.parse_table, name=name))
        tables[version] = ip2asn.load_table(fetched.path)
        locked[name] = Source(fetched.fetched, fetched.sha256)

    fetched = fetch(peeringdb.NAME, peeringdb.URL, partial(peeringdb.parse, name=peeringdb.NAME))
    locked[peeringdb.NAME] = Source(fetched.fetched, fetched.sha256)

    return Sources(tables, peeringdb.load(fetched.path), locked)
