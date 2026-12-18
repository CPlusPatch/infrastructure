{config, ...}: {
  modules.databases.postgresql.keycloak.password = config.sops.secrets."postgresql/keycloak";

  services.keycloak = {
    enable = true;

    database = {
      type = "postgresql";
      username = "keycloak";
      passwordFile = config.sops.secrets."postgresql/keycloak".path;
      name = "keycloak";
      # Goes into a JDBC URL, which needs IPv6 addresses in brackets
      host = "[${config.modules.databases.postgresql.keycloak.host}]";
      useSSL = false;
      createLocally = false;
    };

    settings = {
      hostname = "https://id.cpluspatch.com";
      http-host = "localhost";
      http-port = 6000;
      http-enabled = true;
      proxy-headers = "xforwarded";
      # Single node: skip the JGroups cluster stack. Sessions are persisted in the database
      cache = "local";
    };
  };

  systemd.services.keycloak.serviceConfig = {
    Restart = "always";
    TimeoutSec = 60;
  };

  modules.haproxy.vhosts.keycloak = {
    domain = "id.cpluspatch.com";
    server = "127.0.0.1:${toString config.services.keycloak.settings.http-port}";
    extraRules = ''
      http-request redirect location /realms/default/account/ if { hdr(host) -i id.cpluspatch.com } { path / }
      # Nothing uses master. To recover, run kc.sh bootstrap-admin service (a temporary user is
      # stuck on master's required TOTP), then kcadm.sh --client against port 6000 on the host
      http-request deny deny_status 404 if is_keycloak { path_beg /realms/master/ /admin/master/ /admin/realms/master }
    '';
  };
}
