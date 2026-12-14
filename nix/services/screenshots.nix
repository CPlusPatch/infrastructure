{config, ...}: let
  endpoint = config.modules.endpoints.screenshots;
in {
  # Public at static.cpluspatch.com/shots/ through faithplate, see nix/services/static.nix
  modules.endpoints.screenshots.port = 8890;

  services.nginx = {
    enable = true;
    virtualHosts.screenshots = {
      listen = [
        {
          addr = "[${endpoint.host}]";
          port = endpoint.port;
        }
      ];
      root = "/var/lib/screenshots";
    };
  };

  # Clients upload over SSH as jessew
  systemd.tmpfiles.rules = ["d /var/lib/screenshots 0755 jessew users -"];
}
