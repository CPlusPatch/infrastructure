{
  config,
  lib,
  pkgs,
  ...
}: let
  extensions = ["unaccent" "uuid-ossp" "cube" "earthdistance" "pg_trgm" "vector" "vchord"];
in {
  modules.databases = {
    postgresql.immich = {
      password = config.sops.secrets."postgresql/immich";
      # Extensions need a superuser, and the vector indexes need reindexing when VectorChord
      # changes version (https://docs.immich.app/administration/postgres-standalone/#updating-vectorchord)
      setupSql = ''
        SELECT COALESCE(installed_version, ''') AS vchord_before FROM pg_available_extensions WHERE name = 'vchord' \gset
        ${lib.concatMapStringsSep "\n" (ext: "CREATE EXTENSION IF NOT EXISTS \"${ext}\";") extensions}
        ${lib.concatMapStringsSep "\n" (ext: "ALTER EXTENSION \"${ext}\" UPDATE;") extensions}
        ALTER SCHEMA public OWNER TO immich;
        SELECT COALESCE(installed_version, ''') AS vchord_after FROM pg_available_extensions WHERE name = 'vchord' \gset
        SELECT (:'vchord_before' != ''' AND :'vchord_before' != :'vchord_after') AS vchord_updated \gset
        \if :vchord_updated
          REINDEX INDEX face_index;
          REINDEX INDEX clip_index;
        \endif
      '';
    };
    redis.immich = {
      port = 6381;
      password = config.sops.secrets."redis/immich";
    };
  };

  sops = {
    templates."immich-secrets.env" = {
      owner = "immich";

      content = ''
        DB_PASSWORD=${config.sops.placeholder."postgresql/immich"}
        REDIS_PASSWORD=${config.sops.placeholder."redis/immich"}
      '';
    };
  };

  services.immich = {
    enable = true;

    mediaLocation = "/mnt/fs-01b/immich";

    secretsFile = config.sops.templates."immich-secrets.env".path;

    machine-learning.enable = false;

    environment = {
      UPLOAD_LOCATION = "/mnt/fs-01b/immich/upload";
      LIBRARY_LOCATION = "${config.services.immich.mediaLocation}/library";
      THUMBS_LOCATION = "${config.services.immich.mediaLocation}/thumbs";
      PROFILE_LOCATION = "${config.services.immich.mediaLocation}/profile";
      VIDEO_LOCATION = "${config.services.immich.mediaLocation}/encoded-video";
      BACKUPS_LOCATION = "${config.services.immich.mediaLocation}/backups";
    };

    # On freeman with the other databases, which sets up its extensions (setupSql above).
    # By name: Immich's client splits a bare IPv6 address at a colon, and pg_dump rejects brackets
    database = {
      enable = false;
      host = "freeman.mesh.internal";
      inherit (config.modules.databases.postgresql.immich) port;
      name = "immich";
      user = "immich";
    };

    redis = {
      enable = false;
      inherit (config.modules.databases.redis.immich) host port;
    };
  };

  services.backups.jobs = {
    # Photos are only stored on the storage box otherwise. It's a CIFS mount, not ZFS
    immich-media = {
      source = config.services.immich.mediaLocation;
      zfsSnapshot = false;
    };
  };

  # The media is on the storage box, which is mounted on first access. Fail to start (and
  # retry) while it's unreachable, rather than running without the photos. Not
  # RequiresMountsFor, which would stop Immich whenever the idle share gets unmounted
  systemd.services.immich-server.serviceConfig.ExecStartPre = "${pkgs.coreutils}/bin/test -d ${config.services.immich.mediaLocation}/library";

  # Add CAP_FOWNER to immich to prevent permission errors
  # with a CIFS drive mounted by the user jessew
  systemd.services.immich-server.serviceConfig = {
    AmbientCapabilities = "CAP_FOWNER";
    CapabilityBoundingSet = lib.mkForce "CAP_FOWNER";
  };

  modules.haproxy.vhosts.immich = {
    domain = "photos.cpluspatch.com";
    server = "localhost:${toString config.services.immich.port}";
  };
}
