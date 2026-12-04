# Routine maintenance

## Health

```bash
systemctl --failed
zpool status                 # scrubs run automatically
journalctl -p err -b         # errors since boot
```

## Retention

| What | Kept |
|------|------|
| Nix store | Garbage-collected weekly, generations older than 14 days removed |
| Journald | 500 MB or one month per host, always leaving 2 GB free |
| Prometheus | 90 days or 5 GB, whichever comes first |
| Synapse remote media | 90 days |

`synapse-auto-compressor` on `freeman` compresses Synapse's state tables every night at 04:00.

## Certificates

They renew on their own and reload HAProxy, Postfix and Dovecot as needed. To force a renewal:

```bash
systemctl start acme-order-renew-wildcard-cpluspatch-com
journalctl -u acme-order-renew-wildcard-cpluspatch-com -f
```

The DNS challenge checks propagation through Cloudflare's resolver (1.1.1.1). The local resolver caches the missing TXT record, so the check would never succeed through it.

## Rebooting

1. Check that no backup is running. This should list nothing:

   ```bash
   systemctl list-units --state=activating,active 'restic-*.service' 'pgbackrest-*.service'
   ```

   Around 03:00, the pgBackRest backup to `kleiner` can take a while.
2. Reboot `freeman` last if you're doing all three, since everything else depends on it.

Services on `faithplate` reconnect once `freeman` is back. Versia waits for the databases before starting.
