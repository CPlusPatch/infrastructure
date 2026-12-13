{config, ...}: let
  port = 2586;
in {
  # Declarative users, "name:bcrypt-hash:role". systemd doesn't expand the hash's `$` in env files
  sops.templates."ntfy.env" = {
    content = ''
      NTFY_AUTH_USERS=admin:${config.sops.placeholder."ntfy/admin_password_hash"}:admin
    '';
    restartUnits = ["ntfy-sh.service"];
  };

  services.ntfy-sh = {
    enable = true;
    environmentFile = config.sops.templates."ntfy.env".path;
    settings = {
      base-url = "https://ntfy.cpluspatch.com";
      listen-http = "127.0.0.1:${toString port}";
      behind-proxy = true;
      auth-default-access = "deny-all";
      enable-login = true;
      # ntfy advises 4K for FCM/APNs, but the upstream relay only gets poll requests, not bodies
      message-size-limit = "16K";
      # Self-hosted servers can only reach iOS devices through ntfy.sh's push relay
      upstream-base-url = "https://ntfy.sh";
    };
  };

  modules.haproxy.vhosts.ntfy = {
    domain = "ntfy.cpluspatch.com";
    server = "127.0.0.1:${toString port}";
  };
}
