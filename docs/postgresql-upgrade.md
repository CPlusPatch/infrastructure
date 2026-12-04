# Upgrading PostgreSQL

A major version changes the on-disk format, so it goes through `pg_upgrade`, wrapped in `upgrade-postgresql` (`nix/services/postgresql.nix`). Every service on `faithplate` that uses the database is down meanwhile, usually 10 to 20 minutes.

> [!WARNING]
> Never deploy the new `services.postgresql.package` before running the script. PostgreSQL would start on an empty data directory, and the services would create fresh databases in it.

1. Set `upgradeTo` to the next version and deploy. This only installs the script and the new binaries.
2. Check the clusters are compatible, without stopping anything: `upgrade-postgresql --check`
3. Take a full backup to both repositories: `systemctl start pgbackrest-main-full`, then `pgbackrest-main-full-kleiner`.
4. Stop the services on `faithplate` that use the database, then on `freeman`:

   ```bash
   systemctl stop postgresql
   zfs snapshot zroot/postgresql@pre-pg-upgrade   # the old data directory, for rolling back
   upgrade-postgresql                             # pg_upgrade --link into /var/lib/postgresql/<new>
   ```

5. Set `services.postgresql.package` to the new version and deploy `freeman`. PostgreSQL starts on the upgraded directory.
6. Follow what `pg_upgrade` printed at the end: `vacuumdb --all --analyze-in-stages --missing-stats-only`, and `update_extensions.sql` if it wrote one. The script moves that file and `delete_old_cluster.sh` to `/var/lib/postgresql/upgrade-<new>`, because pgBackRest fails on files it can't read in the data directory.
7. Move the backups to the new version, with the S3 credentials loaded as in [Restoring PostgreSQL](backups.md#postgresql):

   ```bash
   pgbackrest --stanza=main stanza-upgrade
   systemctl start pgbackrest-main-full pgbackrest-main-full-kleiner
   ```

8. Start the services on `faithplate` again.

## Rolling back

Before step 6, stop PostgreSQL, clone the snapshot (`zfs clone zroot/postgresql@pre-pg-upgrade zroot/pg-rollback`), copy the old data directory back from it, and deploy the previous package.

## Cleaning up

Once everything works and a full backup of the new version exists, run `delete_old_cluster.sh` as `postgres` and destroy the snapshot. With `--link` the script only removes the old directory's names for the files.
