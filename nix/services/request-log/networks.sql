DROP TABLE IF EXISTS haproxy.networks_new;

CREATE TABLE haproxy.networks_new AS haproxy.networks;

INSERT INTO haproxy.networks_new
SELECT
    if(isIPv4String(s), 4, 6) AS family,
    if(family = 4, toUInt64(toUInt32(toIPv4OrZero(s))), reinterpretAsUInt64(reverse(unhex(substring(hex(toIPv6(s)), 1, 16))))) AS start,
    if(family = 4, toUInt64(toUInt32(toIPv4OrZero(e))), reinterpretAsUInt64(reverse(unhex(substring(hex(toIPv6(e)), 1, 16))))) AS end,
    asn, country, name
FROM url('https://iptoasn.com/data/ip2asn-combined.tsv.gz', TSV, 's String, e String, asn UInt32, country String, name String')
WHERE asn != 0;

EXCHANGE TABLES haproxy.networks AND haproxy.networks_new;

DROP TABLE haproxy.networks_new;

SYSTEM RELOAD DICTIONARY haproxy.network_dict;
