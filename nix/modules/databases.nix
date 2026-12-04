# Databases that services use. Each service declares its own role or Redis instance, and
# freeman, which hosts them all, creates them from the declarations
{
  config,
  lib,
  infra,
  nodes,
  ...
}: let
  hostConfig = config;
  sopsPlaceholder = config.sops.placeholder;
in {
  options.modules.databases = {
    postgresql = lib.mkOption {
      description = "PostgreSQL roles, each owning the database of the same name";
      default = {};
      type = lib.types.attrsOf (lib.types.submodule ({
        name,
        config,
        ...
      }: {
        options = {
          password = lib.mkOption {
            type = lib.types.attrs;
            description = "sops secret holding the password, as `config.sops.secrets.<name>`";
          };

          collation = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            example = "C";
            description = "LC_COLLATE and LC_CTYPE of the database, which can only be set when the cluster is initialised";
          };

          setupSql = lib.mkOption {
            type = lib.types.nullOr lib.types.lines;
            default = null;
            description = "SQL run as the superuser in the role's database after postgresql-setup, on every boot";
          };

          host = lib.mkOption {
            type = lib.types.str;
            default = infra.ips.freeman;
            readOnly = true;
          };

          port = lib.mkOption {
            type = lib.types.port;
            default = nodes.freeman.config.services.postgresql.settings.port;
            readOnly = true;
          };

          address = lib.mkOption {
            type = lib.types.str;
            default = "${config.host}:${toString config.port}";
            readOnly = true;
          };

          url = lib.mkOption {
            type = lib.types.str;
            default = "postgresql://${name}:${sopsPlaceholder.${config.password.name}}@${config.address}/${name}";
            readOnly = true;
            description = "Connection URL with the password as a sops placeholder, so only usable in `sops.templates`";
          };
        };
      }));
    };

    clickhouse = lib.mkOption {
      description = "ClickHouse users, which can only connect from the declaring host";
      default = {};
      type = lib.types.attrsOf (lib.types.submodule ({
        name,
        config,
        ...
      }: {
        options = {
          password = lib.mkOption {
            type = lib.types.attrs;
            description = "sops secret holding the password, as `config.sops.secrets.<name>`";
          };

          client = lib.mkOption {
            type = lib.types.str;
            default = infra.ips.${hostConfig.networking.hostName};
            readOnly = true;
          };

          host = lib.mkOption {
            type = lib.types.str;
            default = infra.ips.freeman;
            readOnly = true;
          };

          port = lib.mkOption {
            type = lib.types.port;
            default = nodes.freeman.config.services.clickhouse.serverConfig.http_port;
            readOnly = true;
          };

          address = lib.mkOption {
            type = lib.types.str;
            default = "${config.host}:${toString config.port}";
            readOnly = true;
          };

          url = lib.mkOption {
            type = lib.types.str;
            default = "http://${name}:${sopsPlaceholder.${config.password.name}}@${config.address}";
            readOnly = true;
            description = "Connection URL with the password as a sops placeholder, so only usable in `sops.templates`";
          };
        };
      }));
    };

    redis = lib.mkOption {
      description = "Redis instances";
      default = {};
      type = lib.types.attrsOf (lib.types.submodule ({...}: {
        options = {
          port = lib.mkOption {
            type = lib.types.port;
          };

          password = lib.mkOption {
            type = lib.types.attrs;
            description = "sops secret holding the password, as `config.sops.secrets.<name>`";
          };

          host = lib.mkOption {
            type = lib.types.str;
            default = infra.ips.freeman;
            readOnly = true;
          };
        };
      }));
    };
  };
}
