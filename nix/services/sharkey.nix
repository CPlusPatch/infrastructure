{
  config,
  infra,
  inputs,
  nodes,
  pkgs,
  ...
}: let
  # Databases on freeman
  db = nodes.freeman.config.services;
in {
  modules.databases = {
    postgresql.misskey.password = config.sops.secrets."postgresql/sharkey";
    redis.sharkey = {
      port = 6380;
      password = config.sops.secrets."redis/sharkey";
    };
  };

  sops = {
    templates."sharkey.env".content = ''
      MK_CONFIG_DB_PASS=${config.sops.placeholder."postgresql/sharkey"}
      MK_CONFIG_REDIS_PASS=${config.sops.placeholder."redis/sharkey"}
    '';
  };

  modules.sharkey = {
    enable = true;
    # With this host's nixpkgs.config, which permits the insecure pnpm Sharkey builds with
    package =
      (import inputs.nixpkgs-sharkey {
        inherit (pkgs.stdenv.hostPlatform) system;
        inherit (config.nixpkgs) config;
      }).sharkey;

    environmentFiles = [
      config.sops.templates."sharkey.env".path
    ];

    settings = {
      port = 3813;
      # Only reached through HAProxy
      address = "127.0.0.1";
      id = "aidx";
      url = "https://mk.cpluspatch.com/";
      # Defaults of the removed nixpkgs module, kept so default.yml doesn't change
      socket = null;
      mediaDirectory = "/var/lib/sharkey";
      fulltextSearch.provider = "sqlLike";

      db = {
        host = infra.ips.freeman;
        port = db.postgresql.settings.port;
        user = "misskey";
        db = "misskey";
      };

      redis = {
        host = db.redis.servers.sharkey.bind;
        port = db.redis.servers.sharkey.port;
      };

      maxNoteLength = 100000;
    };
  };

  modules.haproxy.vhosts.sharkey = {
    domain = "mk.cpluspatch.com";
    server = "127.0.0.1:${toString config.modules.sharkey.settings.port}";
  };
}
