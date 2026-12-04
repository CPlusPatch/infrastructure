{
  config,
  lib,
  infra,
  nodes,
  ...
}: let
  # Instances declared by the services on every node
  instances = lib.foldl' (all: node: all // node.config.modules.databases.redis) {} (lib.attrValues nodes);
in {
  modules.endpoints = lib.mapAttrs' (name: instance: lib.nameValuePair "redis-${name}" {inherit (instance) port;}) instances;

  # sops-nix restarts nothing when a value changes, and Redis only reads its password at start
  sops.secrets = lib.mapAttrs' (name: instance: lib.nameValuePair instance.password.name {restartUnits = ["redis-${name}.service"];}) instances;

  services.redis = {
    vmOverCommit = true;

    servers =
      lib.mapAttrs (name: instance: {
        enable = true;
        inherit (instance) port;
        bind = infra.ips.freeman;
        requirePassFile = config.sops.secrets.${instance.password.name}.path;
        # Snapshot at most every 5 minutes. Redis' default also snapshots every minute after
        # 10000 changes, which rewrote Sharkey's whole dataset almost every minute (~50 GB a day)
        save = [
          [3600 1]
          [300 1000]
        ];
      })
      instances;
  };

  services.backups.jobs = lib.mapAttrs' (name: instance: lib.nameValuePair "redis-${name}" {source = "/var/lib/redis-${name}";}) instances;
}
