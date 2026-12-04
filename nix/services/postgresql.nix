{
  pkgs,
  config,
  lib,
  infra,
  nodes,
  ...
}: let
  # Roles declared by the services on every node, each owning the database of the same name
  databases = lib.foldl' (all: node: all // node.config.modules.databases.postgresql) {} (lib.attrValues nodes);

  # The sops secret holding each role's password
  roles = lib.mapAttrs (_: db: db.password.name) databases;

  collatedDatabases = lib.filterAttrs (_: db: db.collation != null) databases;

  databaseSetupServices = lib.mapAttrs' (role: db:
    lib.nameValuePair "${role}-database-setup" {
      description = "Set up ${role}'s PostgreSQL database";
      wantedBy = ["multi-user.target"];
      requires = ["postgresql-setup.service"];
      after = ["postgresql-setup.service"];
      path = [config.services.postgresql.finalPackage];
      environment.PGPORT = toString config.services.postgresql.settings.port;
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        User = "postgres";
        Group = "postgres";
      };
      script = ''
        psql -d ${role} -v ON_ERROR_STOP=1 <<'EOF'
        ${db.setupSql}EOF
      '';
    })
  (lib.filterAttrs (_: db: db.setupSql != null) databases);

  # pgbackrest backs up to one repo per run, numbered alphabetically (fastly=1, kleiner=2).
  # kleiner's jobs are offset because only one backup per stanza can run at a time
  backupJobs = {
    full = {
      repo = 1;
      schedule = "Sun 00:00";
      type = "full";
    };
    incr = {
      repo = 1;
      schedule = "Mon..Sat 00:00";
      type = "incr";
    };
    full-kleiner = {
      repo = 2;
      schedule = "Sun 03:00";
      type = "full";
    };
    incr-kleiner = {
      repo = 2;
      schedule = "Mon..Sat 03:00";
      type = "incr";
    };
  };

  # The version upgrade-postgresql moves to, see docs/postgresql-upgrade.md. The script refuses
  # to run once services.postgresql.package matches it
  upgradeTo = pkgs.postgresql_18;
  upgradeExtensions = ps: [ps.vectorchord ps.pgvector];

  upgradePostgresql = let
    cfg = config.services.postgresql;
    # Built like the module's finalPackage, so the upgraded cluster runs the same binaries
    new = upgradeTo.withoutJIT.withPackages upgradeExtensions;
  in
    pkgs.writeShellApplication {
      name = "upgrade-postgresql";
      runtimeInputs = [pkgs.util-linux pkgs.systemd pkgs.coreutils];
      text = ''
        # --check runs pg_upgrade --check against the live cluster and changes nothing
        old_data=${cfg.dataDir}
        old_bin=${cfg.finalPackage}/bin
        new_data=/var/lib/postgresql/${upgradeTo.psqlSchema}
        new_bin=${new}/bin

        if [ "$old_data" = "$new_data" ]; then
          echo "Already running PostgreSQL ${upgradeTo.psqlSchema}" >&2
          exit 1
        fi

        check=false
        if [ "''${1:-}" = --check ]; then
          check=true
          new_data=$(mktemp -d /var/lib/postgresql/upgrade-check.XXXXXX)
          trap 'rm -rf "$new_data"' EXIT
        else
          if [ -e "$new_data" ]; then
            echo "$new_data already exists" >&2
            exit 1
          fi
          systemctl stop postgresql.service
          mkdir "$new_data"
        fi
        chown postgres:postgres "$new_data"
        chmod 0750 "$new_data"

        as_postgres() {
          runuser -u postgres -- env LOCALE_ARCHIVE=/run/current-system/sw/lib/locale/locale-archive "$@"
        }

        # pg_upgrade needs the new cluster to match the old one's encoding, locale and
        # checksums (off here, while PostgreSQL 18 turns them on by default)
        as_postgres "$new_bin/initdb" -D "$new_data" -U ${cfg.superUser} \
          --encoding=UTF8 --locale=en_GB.UTF-8 --locale-provider=libc \
          --no-data-checksums ${lib.escapeShellArgs cfg.initdbArgs}

        cd "$new_data"
        if $check; then
          as_postgres "$new_bin/pg_upgrade" --check \
            -d "$old_data" -D "$new_data" -b "$old_bin" -B "$new_bin" \
            -p ${toString cfg.settings.port} -s /run/postgresql -U ${cfg.superUser}
        else
          as_postgres "$new_bin/pg_upgrade" --link \
            -d "$old_data" -D "$new_data" -b "$old_bin" -B "$new_bin" -U ${cfg.superUser}

          # pg_upgrade leaves its scripts in the data directory, where pgbackrest can't read
          # delete_old_cluster.sh (mode 0700) and so fails every backup
          scripts=/var/lib/postgresql/upgrade-${upgradeTo.psqlSchema}
          mkdir -p "$scripts"
          for file in delete_old_cluster.sh update_extensions.sql; do
            if [ -e "$file" ]; then mv "$file" "$scripts/"; fi
          done
          echo "pg_upgrade's scripts are in $scripts"
        fi
      '';
    };
in {
  # Between pgBackRest's backups (00:00 and 03:00, up to ~35 minutes each), so they don't
  # compete for freeman's 2 CPUs
  services.backups = {
    schedule = "01:00";
    randomizedDelay = "90min";
  };

  sops.templates."init-db.sql" = {
    content = ''
      CREATE USER admin WITH SUPERUSER PASSWORD '${config.sops.placeholder."postgresql/root"}';
      -- Databases with a collation, which ensureDatabases can't create
      ${lib.concatMapStringsSep "\n" (name: "CREATE DATABASE ${name} LC_COLLATE '${collatedDatabases.${name}.collation}' LC_CTYPE '${collatedDatabases.${name}.collation}' TEMPLATE template0;") (lib.attrNames collatedDatabases)}
    '';
    owner = "postgres";
  };

  sops.secrets =
    # sops-nix restarts nothing when a value changes, so a rotated password would never be applied
    lib.genAttrs (lib.attrValues roles) (_: {restartUnits = ["postgresql-set-passwords.service"];})
    // {
      # archive_command (postgres, in the pgbackrest group) and the backup service both read it
      "sftp/backup_private_key" = {
        owner = "pgbackrest";
        mode = "0440";
      };
      "pgbackrest/repo1_cipher_pass" = {};
      "pgbackrest/repo2_cipher_pass" = {};
    };

  # The module refuses keys and cipher passes in the Nix config, as they'd land in the store
  sops.templates."pgbackrest-s3-env" = {
    owner = "pgbackrest";
    group = "pgbackrest";
    mode = "0440";
    # archive-push runs inside PostgreSQL and only reads the file when it starts
    restartUnits = ["postgresql.service"];
    content = ''
      PGBACKREST_REPO1_S3_KEY=${config.sops.placeholder."s3/backups/access_key_id"}
      PGBACKREST_REPO1_S3_KEY_SECRET=${config.sops.placeholder."s3/backups/secret_key"}
      PGBACKREST_REPO1_CIPHER_PASS=${config.sops.placeholder."pgbackrest/repo1_cipher_pass"}
      PGBACKREST_REPO2_CIPHER_PASS=${config.sops.placeholder."pgbackrest/repo2_cipher_pass"}
    '';
  };

  services.pgbackrest = {
    enable = true;

    repos = {
      fastly = {
        type = "s3";
        path = "/pgbackrest";
        cipher-type = "aes-256-cbc";
        s3-bucket = "backups";
        s3-region = "eu-central";
        s3-endpoint = "eu-central.object.fastlystorage.app";
        s3-uri-style = "path";
        # Retention is per repository, an unindexed retention-full only applies to repo1
        retention-full = 4;
        # Incremental backups store changed blocks of the 1 GB segments, which needs bundling
        bundle = true;
        block = true;
      };

      kleiner = {
        type = "sftp";
        sftp-host = infra.kleiner.address;
        sftp-host-user = "jessew";
        path = "/mnt/HDD1/Backups/Infra/pgbackrest";
        cipher-type = "aes-256-cbc";
        sftp-private-key-file = config.sops.secrets."sftp/backup_private_key".path;
        sftp-host-key-check-type = "fingerprint";
        sftp-host-key-hash-type = "sha256";
        # SHA-256 of kleiner's ECDSA P-384 host key (libssh2 has no ML-DSA), in hex:
        # ssh-keyscan -t ecdsa kleiner 2>/dev/null | awk '{print $3}' | base64 -d | sha256sum
        sftp-host-fingerprint = "162aef51483f8b0b26a7ce3fc7d7f97ebe4d1f83fb4d9cdf5e473e5805cceeb0";
        retention-full = 4;
        bundle = true;
        block = true;
      };
    };

    stanzas.main = {
      instances.localhost = {
        path = config.services.postgresql.dataDir;
        user = "postgres";
      };

      jobs = lib.mapAttrs (name: job: {inherit (job) schedule type;}) backupJobs;

      settings = {
        start-fast = true;
      };
    };

    settings = {
      # freeman has 2 CPUs, shared with PostgreSQL itself
      process-max = 2;
      compress-type = "zst";

      # Synchronous archive-push stops at the first failing repo, so an unreachable kleiner
      # would leave Fastly without WAL. Async pushes to each repo independently
      archive-async = true;
      spool-path = "/var/spool/pgbackrest";
      # WAL a down repo hasn't received, dropped past this to protect the disk. Busy segments
      # don't compress on ZFS, so it has to fit uncompressed
      archive-push-queue-max = "8GiB";
      log-level-console = "warn";
      log-level-file = "off"; # journald captures all output
    };
  };

  systemd.services =
    lib.mapAttrs' (name: job:
      lib.nameValuePair "pgbackrest-main-${name}" {
        serviceConfig = {
          EnvironmentFile = config.sops.templates."pgbackrest-s3-env".path;
          # stanza-create checks every repo and can't be limited to one, so don't let an
          # unreachable kleiner stop the backups to Fastly ("-" ignores failures)
          ExecStartPre = lib.mkForce "-${lib.getExe pkgs.pgbackrest} --stanza=main stanza-create";
          ExecStart = lib.mkForce "${lib.getExe pkgs.pgbackrest} --stanza=main --repo=${toString job.repo} backup --type=${job.type}";
        };
      })
    backupJobs
    // databaseSetupServices
    // {
      # S3 credentials for archive-push, through archive_command
      postgresql = {
        serviceConfig = {
          EnvironmentFile = config.sops.templates."pgbackrest-s3-env".path;
          # Async archive-push runs inside the service's sandbox
          ReadWritePaths = ["/var/spool/pgbackrest"];
        };
      };

      # pg_stat_statements' view, read by the Prometheus exporter from the postgres database
      postgresql-stat-statements = {
        description = "Set up pg_stat_statements";
        wantedBy = ["multi-user.target"];
        requires = ["postgresql-setup.service"];
        after = ["postgresql-setup.service"];
        path = [config.services.postgresql.finalPackage];
        environment.PGPORT = toString config.services.postgresql.settings.port;
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          User = "postgres";
          Group = "postgres";
        };
        script = ''
          psql -d postgres -v ON_ERROR_STOP=1 <<'EOF'
            CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
            ALTER EXTENSION pg_stat_statements UPDATE;
          EOF
        '';
      };

      # Here rather than with Synapse so it connects as the superuser over the socket, since the
      # compressor only takes a password on its command line. It works as the synapse role
      synapse-auto-compressor = {
        description = "Compress Synapse's state tables";
        requires = ["postgresql.target"];
        after = ["postgresql.target"];
        startAt = "04:00";
        serviceConfig = {
          Type = "oneshot";
          User = "postgres";
          Group = "postgres";
          ExecStart = lib.escapeShellArgs [
            "${pkgs.rust-synapse-compress-state}/bin/synapse_auto_compressor"
            "-p"
            "host=/run/postgresql port=${toString config.services.postgresql.settings.port} user=postgres dbname=synapse options=-crole=synapse"
            # Defaults of the NixOS module: 100 chunks of 500 state groups per run
            "-c"
            "500"
            "-n"
            "100"
            "-l"
            "100,50,25"
          ];
        };
      };

      # Runs on every boot and deploy, so it also undoes manual password changes
      postgresql-set-passwords = {
        description = "Set PostgreSQL role passwords";
        wantedBy = ["multi-user.target"];
        requires = ["postgresql-setup.service"];
        after = ["postgresql-setup.service"];
        restartTriggers = [(builtins.toJSON roles)];
        path = [config.services.postgresql.finalPackage];
        environment.PGPORT = toString config.services.postgresql.settings.port;
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          User = "postgres";
          Group = "postgres";
          # Read as root, so the secrets can keep their default owner
          LoadCredential = lib.mapAttrsToList (role: secret: "${role}:${config.sops.secrets.${secret}.path}") roles;
        };
        script = lib.concatMapStrings (role: ''
          # The password stays off the command line, and pg_stat_statements would store it as text
          psql -d postgres -v ON_ERROR_STOP=1 <<'EOF'
            \set password `cat "$CREDENTIALS_DIRECTORY/${role}"`
            SET pg_stat_statements.track_utility = off;
            ALTER ROLE "${role}" WITH PASSWORD :'password';
          EOF
        '') (lib.attrNames roles);
      };
    };

  modules.endpoints.postgresql.port = config.services.postgresql.settings.port;

  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_18;
    # Immich's vector search
    extensions = upgradeExtensions;
    initialScript = config.sops.templates."init-db.sql".path;

    ensureDatabases = lib.attrNames roles;
    ensureUsers =
      map (role: {
        name = role;
        ensureDBOwnership = true;
      })
      (lib.attrNames roles);

    authentication = ''
      # Managed by a Nix module
      host  all       all      127.0.0.1/32     scram-sha-256
      host  all       all      ::1/128          scram-sha-256
      # kleiner, for admin access
      host  all       all      ${infra.mesh.kleiner}/128  scram-sha-256
      # The servers, over the WireGuard mesh
      ${lib.concatMapStringsSep "\n" (ip: "host  all       all      ${ip}/128  scram-sha-256") (lib.attrValues infra.ips)}
    '';

    settings = {
      port = 5432;

      # VectorChord has to be loaded at startup. pg_stat_statements tracks query statistics,
      # exported to Prometheus
      shared_preload_libraries = ["vchord" "pg_stat_statements"];
      track_io_timing = true;

      # ZFS never tears a page with a recordsize of 8K or more (zroot/postgresql is 32K), and
      # being copy-on-write gains nothing from zero-filled or recycled WAL segments
      full_page_writes = false;
      wal_init_zero = false;
      wal_recycle = false;

      # 400k instead of 1.5M dead rows in Sharkey's notes before a vacuum
      autovacuum_vacuum_scale_factor = 0.05;
      autovacuum_vacuum_insert_scale_factor = 0.05;

      # The stanza is called main, not the module's default
      archive_command = lib.mkForce ''${lib.getExe pkgs.pgbackrest} --stanza=main archive-push "%p"'';
      archive_mode = "on";
      archive_timeout = "300";

      # Includes Tailscale's address whenever it comes up. The firewall and the rules above
      # only let in the mesh and Tailscale
      listen_addresses = lib.mkForce "*";

      # pgtune: 4 GB RAM, 2 CPUs, 100 connections, web workload, SSD. The cache size is
      # shared_buffers plus ZFS' cache, which is capped at 1 GiB on freeman
      max_connections = "100";
      shared_buffers = "1GB";
      effective_cache_size = "2GB";
      maintenance_work_mem = "256MB";
      checkpoint_completion_target = "0.9";
      wal_buffers = "16MB";
      default_statistics_target = "100";
      random_page_cost = "1.1";
      effective_io_concurrency = "200";
      work_mem = "5242kB";
      huge_pages = "off";
      min_wal_size = "1GB";
      max_wal_size = "4GB";
    };
  };

  environment.systemPackages = [upgradePostgresql];

  systemd.tmpfiles.rules = [
    # Lock directory for the backup jobs. archive-push uses PostgreSQL's private /tmp, which is
    # fine as it takes different locks
    "d /tmp/pgbackrest 1777 root root -"
    # Spool for async archive-push, which runs as postgres
    "d /var/spool/pgbackrest 0750 postgres postgres -"
  ];
}
