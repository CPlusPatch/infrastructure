# Sharkey, from the NixOS module nixpkgs removed on 2026-11-14 (with pkgs.sharkey).
# Only the parts used here are kept: the service and its config file. The unit, user and
# state directory are unchanged, so existing data keeps working.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.modules.sharkey;
  settingsFormat = pkgs.formats.yaml {};
in {
  options.modules.sharkey = {
    enable = lib.mkEnableOption "Sharkey";

    package = lib.mkOption {
      type = lib.types.package;
      description = "Sharkey package. nixpkgs no longer has one, so it comes from a pinned revision";
    };

    environmentFiles = lib.mkOption {
      type = lib.types.listOf lib.types.path;
      default = [];
      description = "Files with environment variables, for secrets (`MK_CONFIG_*`)";
    };

    settings = lib.mkOption {
      type = settingsFormat.type;
      default = {};
      description = "Contents of `default.yml`, see Sharkey's `.config/example.yml`";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.sharkey = {
      description = "Sharkey";
      documentation = ["https://docs.joinsharkey.org/"];
      wantedBy = ["multi-user.target"];
      startLimitBurst = 5;
      startLimitIntervalSec = 60;
      environment.MISSKEY_CONFIG_DIR = "/etc/sharkey";

      serviceConfig = {
        Type = "simple";
        ExecStart = "${lib.getExe cfg.package} migrateandstart";
        EnvironmentFile = cfg.environmentFiles;
        DynamicUser = true;
        TimeoutSec = 60;
        Restart = "always";
        SyslogIdentifier = "sharkey";
        ConfigurationDirectory = "sharkey";
        RuntimeDirectory = "sharkey";
        StateDirectory = "sharkey";
        CapabilityBoundingSet = "";
        LockPersonality = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        PrivateUsers = true;
        PrivateTmp = true;
        ProcSubset = "pid";
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        ProtectSystem = "strict";
        ReadWritePaths = [cfg.settings.mediaDirectory];
        RestrictAddressFamilies = "AF_INET AF_INET6 AF_UNIX AF_NETLINK";
        RestrictNamespaces = true;
        RestrictRealtime = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "~@cpu-emulation @debug @mount @obsolete @privileged @resources"
          "@chown"
        ];
        UMask = "0077";
      };
    };

    environment.etc."sharkey/default.yml".source = settingsFormat.generate "config.yml" cfg.settings;
  };
}
