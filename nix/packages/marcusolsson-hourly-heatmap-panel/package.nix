# Not in nixpkgs. Used by the dashboard made in the Grafana UI
{
  grafanaPlugins,
  lib,
}:
grafanaPlugins.grafanaPlugin {
  pname = "marcusolsson-hourly-heatmap-panel";
  version = "2.0.1";

  packages.any = {
    hash = "sha256-HVhYHceT2AE8JN/pfmVWpECVCA4AcUQXbsqpUillspg=";
    url = "https://grafana.com/api/plugins/marcusolsson-hourly-heatmap-panel/versions/2.0.1/download";
  };

  meta = {
    description = "Heatmap for the hours of the day";
    license = lib.licenses.asl20;
  };
}
