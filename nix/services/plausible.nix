{
  config,
  lib,
  ...
}: let
  pg = config.modules.databases.postgresql.plausible;
  ch = config.modules.databases.clickhouse.plausible;
in {
  modules.databases.postgresql.plausible.password = config.sops.secrets."postgresql/plausible";
  modules.databases.clickhouse.plausible.password = config.sops.secrets."clickhouse/plausible_password";

  sops.templates."plausible.env" = {
    content = ''
      DATABASE_URL=postgres://plausible:${config.sops.placeholder."postgresql/plausible"}@${pg.address}/plausible?pool_size=5
      CLICKHOUSE_DATABASE_URL=${ch.url}/plausible_events_db
    '';
  };

  services.plausible = {
    enable = true;

    server = {
      disableRegistration = true;
      baseUrl = "https://logs.cpluspatch.com";
      port = 10239;
      secretKeybaseFile = config.sops.secrets."plausible/secret_key_base".path;
    };

    database = {
      postgres = {
        setup = false;
      };

      clickhouse = {
        # The real URL, with credentials, is set in plausible.env
        url = "http://${ch.address}/plausible_events_db";
        setup = false;
      };
    };
  };

  # HACK: Inject the database URLs, because the service config doesn't have an option for them.
  # SECRET_KEY_BASE is already loaded by the module from server.secretKeybaseFile
  systemd.services.plausible = {
    # Remove the default NixOS DATABASE_URL that just points to a local socket for some reason
    environment.DATABASE_URL = lib.mkForce null;
    # Credentials can't go in the Nix store
    environment.CLICKHOUSE_DATABASE_URL = lib.mkForce null;
    # The databases are on an IPv6 address, which Plausible only connects to with these set
    environment.ECTO_IPV6 = "true";
    environment.ECTO_CH_IPV6 = "true";
    serviceConfig = {
      EnvironmentFile = config.sops.templates."plausible.env".path;
    };
  };

  modules.haproxy.vhosts.plausible = {
    domain = "logs.cpluspatch.com";
    server = "127.0.0.1:${toString config.services.plausible.server.port}";
  };
}
