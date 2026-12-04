{
  config,
  pkgs,
  nodes,
  ...
}: let
  garage = nodes.eli.config.modules.endpoints.garage-s3;
in {
  modules.databases.postgresql.nextcloud.password = config.sops.secrets."postgresql/nextcloud";

  sops = {
    templates."nextcloud-secrets.json" = {
      owner = "nextcloud";
      content = builtins.toJSON {
        secret = config.sops.placeholder."nextcloud/secret";
      };
    };

    secrets."postgresql/nextcloud".owner = "nextcloud";
    secrets."s3/nextcloud/secret_key".owner = "nextcloud";
  };

  services.nextcloud = {
    enable = true;

    caching = {
      apcu = true;
      redis = true;
    };

    package = pkgs.nextcloud35;

    configureRedis = true;
    enableImagemagick = true;
    hostName = "cloud.cpluspatch.com";
    https = true;
    maxUploadSize = "10G";

    # The default allows 120 PHP workers (~70 MB each), enough to run faithplate out of memory
    poolSettings = {
      "pm" = "dynamic";
      "pm.max_children" = "16";
      "pm.start_servers" = "4";
      "pm.min_spare_servers" = "2";
      "pm.max_spare_servers" = "6";
      "pm.max_requests" = "500";
      "pm.status_path" = "/status";
    };

    phpOptions = {
      "opcache.interned_strings_buffer" = "20";
    };

    extraApps = {
      inherit
        (pkgs.nextcloud35Packages.apps)
        mail
        calendar
        contacts
        notes
        impersonate
        tasks
        user_oidc
        music
        twofactor_webauthn
        ;
      # Not in nixpkgs, so pinned by hand. Bump from https://apps.nextcloud.com/apps/budget
      budget = pkgs.fetchNextcloudApp {
        url = "https://github.com/otherworld-dev/Budget/releases/download/v3.4.0/budget.tar.gz";
        hash = "sha256-VqnDNPZkVrmt8K+4osmNFGMkuJ07/H1i4C1CkT+9eQ4=";
        license = "agpl3Plus";
      };
    };

    config = {
      # Without brackets, which reach libpq as part of the name. Nextcloud splits the port off at the last colon
      dbhost = with config.modules.databases.postgresql.nextcloud; "${host}:${toString port}";
      dbname = "nextcloud";
      dbpassFile = config.sops.secrets."postgresql/nextcloud".path;
      dbtype = "pgsql";
      dbuser = "nextcloud";

      objectstore.s3 = {
        enable = true;
        bucket = "cloud";
        verify_bucket_exists = true;
        # Garage on eli, over the mesh. In brackets, as Nextcloud puts it in a URL
        hostname = "[${garage.host}]";
        port = garage.port;
        useSsl = false;
        region = "eu-central";
        key = "GK7ce678bc92fc0d915d746e42";
        secretFile = config.sops.secrets."s3/nextcloud/secret_key".path;
        usePathStyle = true;
      };
    };

    secretFile = config.sops.templates."nextcloud-secrets.json".path;

    settings = {
      default_phone_region = "FR";
      overwriteprotocol = "https";
      trusted_proxies = [
        "127.0.0.1/32"
        "::1/128"
      ];
      # Non-file loggers aren't supported for whatever reason
      log_type = "file";

      maintenance_window_start = 1;
    };
  };

  modules.haproxy.vhosts.nextcloud = {
    domain = "cloud.cpluspatch.com";
    server = "127.0.0.1:${toString config.services.nginx.defaultHTTPListenPort}";
    extraRules = ''
      acl is_dav_url_discovery path /.well-known/caldav /.well-known/carddav
      http-request redirect location /remote.php/dav/ code 301 if is_nextcloud is_dav_url_discovery
    '';
  };
}
