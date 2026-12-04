# Backups

Every backup goes to two places:

| Repository | Where |
|------------|-------|
| S3 at Fastly | `eu-central.object.fastlystorage.app`, bucket `backups` |
| SFTP to `kleiner` | `kleiner:/mnt/HDD1/Backups/Infra` |

## Files (restic)

A service adds `services.backups.jobs.<name>.source = "/var/lib/<name>";`. `nix/modules/backups.nix` turns that into a restic job, `s3-<name>`, that runs daily at a random time between midnight and 03:00 (01:00 to 02:30 on `freeman`, around pgBackRest's backups).

Before each run, the job snapshots the ZFS dataset holding the source and backs up the snapshot, so files that change mid-run are captured consistently. After a successful run, `restic-copy-<name>` copies the new snapshots to `kleiner`. The source is only read once, and when `kleiner` is off, the next copy catches up.

Every Sunday from 05:00, `restic-maintenance-<name>` prunes both repositories to 7 daily, 5 weekly and 12 monthly snapshots, and checks them by reading back a random 10% of the data.

`immich-media` backs up the photos on the Hetzner storage box (`/mnt/fs-01b/immich`). That's CIFS, so it skips the ZFS snapshot (`zfsSnapshot = false`). Immich's database is on `freeman`, so pgBackRest covers it.

> [!WARNING]
> Services with `DynamicUser` keep their data in `/var/lib/private/<name>`, and `/var/lib/<name>` is only a symlink. restic stores a symlink as a symlink, so the source must be the real directory. This went unnoticed for months on three services.

## PostgreSQL (pgBackRest)

WAL is archived continuously to both repositories, so a restore can go to any point in time. Full backups run on Sundays and incremental ones the other days:

| Repo | Where | Time |
|------|-------|------|
| 1 | Fastly S3, `/pgbackrest` | 00:00 |
| 2 | `kleiner` | 03:00 |

Each repository keeps 4 full backups, about a month of history. Both are encrypted with AES-256, each with its own passphrase (`pgbackrest/repo1_cipher_pass` and `repo2_cipher_pass` in `secrets/freeman.yaml`), so a restore on a new host needs the admin age key.

Archiving is asynchronous, so each repository receives WAL independently. When `kleiner` is off, Fastly stays current and PostgreSQL keeps the WAL `kleiner` hasn't received yet. Past 8 GiB (`archive-push-queue-max`) that WAL is dropped to protect the disk, and `kleiner` can't restore past that point until its next full backup.

## Not backed up

- Nextcloud's files, Versia's media and Sharkey's media. They live only in Fastly buckets.
- Nextcloud's `/var/lib/nextcloud`, which holds `config.php` and its instance secrets.
- Prometheus' data. Compaction rewrites it every day, so each backup would add hundreds of megabytes of metrics that are only useful while recent.

## Checking on them

```bash
systemctl list-timers 'restic-*' 'pgbackrest-*'
journalctl -u restic-backups-s3-synapse -u restic-copy-synapse -n 30
restic-s3-synapse snapshots
```

The Grafana dashboard's backup table shows how long ago each job last ran. `BackupStale` and `WalArchivingStalled` [alert](monitoring.md#alerts) when they stop.

## Restoring

Stop the service before restoring over its data, and restore into a temporary directory first when you can.

### From restic

Every job has a wrapper for each repository, `restic-s3-<name>` and `restic-sftp-<name>` (`kleiner`), with the credentials loaded.

Snapshots taken from ZFS keep the snapshot path, `<dataset mount point>/.zfs/snapshot/restic-s3-<name>/<rest of the source>`, so point the restore at that subfolder. It's the same on `kleiner`, whose snapshots are copies.

```bash
restic-s3-vaultwarden snapshots

# Restore the latest snapshot's contents into /tmp/restore
restic-s3-vaultwarden restore 'latest:/.zfs/snapshot/restic-s3-vaultwarden/var/lib/vaultwarden' --target /tmp/restore

# Add --dry-run to see what would be restored without writing anything
# Use a snapshot ID instead of "latest" for an older one
# From kleiner instead: restic-sftp-vaultwarden, same path. Its snapshots from before October
# 2026 were made directly, with restic-sftp-vaultwarden in the path instead
```

Then stop the service, move its directory aside, copy the restored one into place with the right owner, and start it again.

`immich-media` has no snapshot prefix: `restic-s3-immich-media restore latest --target /tmp/restore` gives `/tmp/restore/mnt/fs-01b/immich`.

### PostgreSQL

pgBackRest needs the S3 credentials and the passphrases from the environment file, or even `info` fails. Open a shell as `postgres` with them loaded:

```bash
sudo -u postgres bash
set -a; . /run/secrets/rendered/pgbackrest-s3-env; set +a

pgbackrest --stanza=main info    # backups in both repos
```

Then, with PostgreSQL stopped (`systemctl stop postgresql` from a root shell):

```bash
# Latest backup plus all archived WAL. Uses repo 1, falling back to repo 2
pgbackrest --stanza=main restore --delta

# Restore from kleiner instead
pgbackrest --stanza=main restore --delta --repo=2

# Point in time
pgbackrest --stanza=main restore --delta --type=time \
  --target='2026-10-05 14:30:00+02' --target-action=promote
```

and `systemctl start postgresql` afterwards.

`--delta` reuses files that haven't changed instead of needing an empty data directory.

> [!WARNING]
> A restore rolls back every database on `freeman` at once. To recover a single database, restore to a scratch data directory with `--pg1-path`, start a temporary instance on another port, and `pg_dump` what you need from it.
