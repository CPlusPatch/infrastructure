"""Fetches and reads all the sources once."""

from collections import Counter
from dataclasses import dataclass
from functools import partial

from banlist.classify.service import ServiceIndex
from banlist.model import Import, ImportLock, Network, Origin, Source
from banlist.ranges import collapse, sort_key
from banlist.sources import SourceError, clouds, ip2asn, peeringdb
from banlist.sources.cache import Fetch
from banlist.sources.prefixes import FORMATS


@dataclass(frozen=True)
class Sources:
    tables: dict[int, ip2asn.Table]
    peeringdb: dict[int, str]
    services: ServiceIndex
    locked: dict[str, Source]

    def origins(self, network: Network) -> Counter[Origin]:
        return ip2asn.origins(self.tables[network.version], network)

    def asn_networks(self, asn: int) -> tuple[Network, ...]:
        """Every network the AS originates in both tables; an AS announcing nothing is an error."""
        networks = tuple(
            network
            for version, table in self.tables.items()
            for network in ip2asn.networks_of(table, version, asn)
        )

        if not networks:
            msg = (
                f"AS{asn} announces no routes in the ip2asn tables, so banning it would do nothing"
            )
            raise SourceError(msg)

        return networks


def load_sources(fetch: Fetch) -> Sources:
    tables: dict[int, ip2asn.Table] = {}
    locked: dict[str, Source] = {}

    for version, (name, url) in ip2asn.SOURCES.items():
        fetched = fetch(name, url, partial(ip2asn.parse_table, name=name))
        tables[version] = ip2asn.load_table(fetched.path)
        locked[name] = Source(fetched.fetched, fetched.sha256)

    fetched = fetch(peeringdb.NAME, peeringdb.URL, partial(peeringdb.parse, name=peeringdb.NAME))
    locked[peeringdb.NAME] = Source(fetched.fetched, fetched.sha256)

    published, cloud_sources = clouds.load(fetch)
    locked.update(cloud_sources)

    return Sources(tables, peeringdb.load(fetched.path), ServiceIndex(published), locked)


def load_import(fetch: Fetch, source: Import) -> ImportLock:
    name = f"import-{source.name}"
    parse = FORMATS[source.format]
    fetched = fetch(name, source.url, lambda data: parse(data, name))
    ranges = tuple(sorted(collapse(parse(fetched.path.read_bytes(), name)), key=sort_key))

    return ImportLock(fetched.fetched, fetched.sha256, ranges)
