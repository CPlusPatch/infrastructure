{
  config,
  pkgs,
  infra,
  ...
}: {
  services.nginx.virtualHosts."static.cpluspatch.com" = {
    # Serve all of pkgs.cpluspatch-pages/
    locations."/pages/" = {
      alias = "${pkgs.cpluspatch-pages}/";

      # Enable CORS
      extraConfig = ''
        add_header 'Access-Control-Allow-Origin' '*';
        add_header 'Access-Control-Allow-Methods' 'GET, POST, OPTIONS';
        add_header 'Access-Control-Allow-Headers' 'Content-Type';
      '';
    };

    # Screenshots live on freeman, see nix/services/screenshots.nix
    locations."/shots/".proxyPass = "http://[${infra.ips.freeman}]:8890/";
  };

  modules.haproxy.vhosts.static = {
    domain = "static.cpluspatch.com";
    server = "127.0.0.1:${toString config.services.nginx.defaultHTTPListenPort}";
  };
}
