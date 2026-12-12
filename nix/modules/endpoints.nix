# Services other hosts connect to, opened on the mesh only. See docs/architecture.md.
# Prometheus scrapes the ones that set `metrics`
{
  config,
  lib,
  infra,
  ...
}: let
  hostConfig = config;
  clientNames = lib.attrNames (removeAttrs infra.mesh (lib.attrNames infra.hosts));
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

        clients = lib.mkOption {
          description = "Mesh peers that aren't servers and may connect; the servers always may";
          default = [];
          type = lib.types.listOf (lib.types.enum clientNames);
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

  # Runs before the final refuse rule, and the firewall flushes nixos-fw on reload
  config.networking.firewall.extraCommands = lib.concatStrings (lib.mapAttrsToList (name: endpoint:
    lib.concatMapStrings (address: ''
      ip6tables -A nixos-fw -i wg-mesh -s ${address}/128 -p tcp --dport ${toString endpoint.port} -j nixos-fw-accept
    '') (lib.attrValues infra.ips ++ map (client: infra.mesh.${client}) endpoint.clients))
  config.modules.endpoints);
}
