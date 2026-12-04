# Network services that other hosts connect to. The host that runs a service declares its port,
# and consumers read the address through `nodes.<host>.config.modules.endpoints.<name>`.
# Their ports are open on the WireGuard mesh only. Prometheus scrapes the ones that set `metrics`
{
  config,
  lib,
  infra,
  ...
}: let
  hostConfig = config;
in {
  options.modules.endpoints = lib.mkOption {
    description = "Services reachable over the WireGuard mesh, by name";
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
          default = "[${config.host}]:${toString config.port}";
          readOnly = true;
        };

        url = lib.mkOption {
          type = lib.types.str;
          default = "http://${config.address}";
          readOnly = true;
        };

        metrics = lib.mkOption {
          description = "Scraped by Prometheus as this job; the instance label defaults to the host name";
          default = null;
          type = lib.types.nullOr (lib.types.submodule {
            options = {
              job = lib.mkOption {
                type = lib.types.str;
              };

              labels = lib.mkOption {
                type = lib.types.attrsOf lib.types.str;
                default = {};
              };
            };
          });
        };
      };
    }));
  };

  config.networking.firewall.interfaces.wg-mesh.allowedTCPPorts = lib.mapAttrsToList (name: endpoint: endpoint.port) config.modules.endpoints;
}
