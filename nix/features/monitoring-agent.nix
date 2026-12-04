# Exposes host metrics to Prometheus on freeman, over the WireGuard mesh
{config, ...}: {
  modules.endpoints.node-exporter = {
    port = config.services.prometheus.exporters.node.port;
    metrics.job = "node";
  };

  services.prometheus.exporters.node = {
    enable = true;
    listenAddress = "[${config.modules.endpoints.node-exporter.host}]";
    # systemd: failed units and backup timers. zfs: pool health and ARC (enabled by default)
    enabledCollectors = ["systemd"];
  };

  # Cap logs, journald deletes the oldest entries when over the limits
  services.journald.settings.Journal = {
    SystemMaxUse = "500M";
    SystemKeepFree = "2G";
    MaxRetentionSec = "1month";
  };
}
