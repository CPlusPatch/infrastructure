# Network services that other hosts connect to. The host that runs a service declares its port,
# and consumers read the address through `nodes.<host>.config.modules.endpoints.<name>`
{
  config,
  lib,
  infra,
  ...
}: let
  hostConfig = config;
in {
  options.modules.endpoints = lib.mkOption {
    description = "Services reachable over the private network, by name";
    default = {};
    type = lib.types.attrsOf (lib.types.submodule ({config, ...}: {
      options = {
        port = lib.mkOption {
          type = lib.types.port;
        };

        host = lib.mkOption {
          type = lib.types.str;
          default = infra.ips.${hostConfig.networking.hostName};
          readOnly = true;
        };

        address = lib.mkOption {
          type = lib.types.str;
          default = "${config.host}:${toString config.port}";
          readOnly = true;
        };

        url = lib.mkOption {
          type = lib.types.str;
          default = "http://${config.address}";
          readOnly = true;
        };
      };
    }));
  };
}
