CREATE DATABASE IF NOT EXISTS haproxy;

CREATE TABLE IF NOT EXISTS haproxy.networks (
    family UInt64,
    start UInt64,
    end UInt64,
    asn UInt32,
    country LowCardinality(String),
    name String
) ENGINE = MergeTree ORDER BY (family, start);

CREATE DICTIONARY IF NOT EXISTS haproxy.network_dict (
    family UInt64,
    start UInt64,
    end UInt64,
    asn UInt32,
    country String,
    name String
) PRIMARY KEY family
SOURCE(CLICKHOUSE(DB 'haproxy' TABLE 'networks'))
LIFETIME(MIN 3600 MAX 7200)
LAYOUT(RANGE_HASHED())
RANGE(MIN start MAX end);

CREATE TABLE IF NOT EXISTS haproxy.requests (
    time DateTime64(3),
    ip IPv6,
    host LowCardinality(String),
    method LowCardinality(String),
    path String,
    status UInt16,
    backend LowCardinality(String),
    user_agent String,
    bytes UInt64,
    duration_ms UInt32,
    tls_version LowCardinality(String),
    family UInt64 MATERIALIZED if(substring(hex(ip), 1, 24) = '00000000000000000000FFFF', 4, 6),
    network UInt64 MATERIALIZED if(family = 4,
        toUInt64(reinterpretAsUInt32(reverse(unhex(substring(hex(ip), 25, 8))))),
        reinterpretAsUInt64(reverse(unhex(substring(hex(ip), 1, 16))))),
    asn UInt32 MATERIALIZED dictGetOrDefault('haproxy.network_dict', 'asn', family, network, toUInt32(0)),
    as_name LowCardinality(String) MATERIALIZED dictGetOrDefault('haproxy.network_dict', 'name', family, network, ''),
    country LowCardinality(String) MATERIALIZED dictGetOrDefault('haproxy.network_dict', 'country', family, network, '')
) ENGINE = MergeTree
PARTITION BY toDate(time)
ORDER BY (host, time)
TTL toDate(time) + INTERVAL 30 DAY
SETTINGS ttl_only_drop_parts = 1;
