"""Finds the cloud service and region of a range in the ranges the providers publish."""

import bisect
from collections import defaultdict
from collections.abc import Iterable
from typing import NamedTuple

from banlist.model import Network, Published, Service
from banlist.ranges import sort_key

# Generic services lose, then entries without a region, then the earlier entry
type Rank = tuple[bool, bool, int]
type Pair = tuple[str, str | None]


class _Best(NamedTuple):
    rank: Rank
    pair: Pair


class ServiceIndex:
    def __init__(self, published: Iterable[Published]) -> None:
        best: dict[Network, _Best] = {}

        for position, item in enumerate(published):
            rank = (item.generic, item.region is None, position)

            if item.network not in best or rank < best[item.network].rank:
                best[item.network] = _Best(rank, (item.service, item.region))

        self._best = best
        self._starts: dict[int, list[int]] = defaultdict(list)
        self._sorted: dict[int, list[Network]] = defaultdict(list)
        lengths: defaultdict[int, set[int]] = defaultdict(set)

        for network in sorted(best, key=sort_key):
            self._starts[network.version].append(int(network.network_address))
            self._sorted[network.version].append(network)
            lengths[network.version].add(network.prefixlen)

        self._lengths = {version: sorted(found, reverse=True) for version, found in lengths.items()}

    def lookup(self, network: Network) -> Service | None:
        """The service of the smallest published range holding the network, else the one that
        covers most of the published ranges inside it."""
        for length in self._lengths.get(network.version, []):
            if length <= network.prefixlen:
                found = self._best.get(network.supernet(new_prefix=length))

                if found:
                    return Service(*found.pair, 0)

        return self._inside(network)

    def _inside(self, network: Network) -> Service | None:
        version = network.version
        starts = self._starts[version]
        end = int(network.broadcast_address)
        addresses: defaultdict[Pair, int] = defaultdict(int)
        ranks: dict[Pair, Rank] = {}

        for index in range(bisect.bisect_left(starts, int(network.network_address)), len(starts)):
            if starts[index] > end:
                break

            inner = self._sorted[version][index]
            found = self._best[inner]
            addresses[found.pair] += inner.num_addresses
            ranks[found.pair] = min(found.rank, ranks.get(found.pair, found.rank))

        if not addresses:
            return None

        winner = min(addresses, key=lambda pair: (-addresses[pair], ranks[pair]))

        return Service(*winner, len(addresses) - 1)
