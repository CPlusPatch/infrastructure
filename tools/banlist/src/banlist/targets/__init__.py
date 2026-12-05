"""Render targets by name."""

from banlist.targets.base import Target
from banlist.targets.caddy import CADDY
from banlist.targets.haproxy import HAPROXY
from banlist.targets.haproxy_nix import HAPROXY_NIX
from banlist.targets.nftables import NFTABLES

TARGETS: dict[str, Target] = {
    target.name: target for target in (NFTABLES, HAPROXY_NIX, HAPROXY, CADDY)
}
