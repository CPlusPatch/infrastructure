# Where HAProxy's requests are stored on freeman (see request-log.nix on faithplate), and the
# IP-to-network table that the requests' AS number, name and country come from
{config, ...}: let
  client = "${config.services.clickhouse.package}/bin/clickhouse-client";
  systemctl = "${config.systemd.package}/bin/systemctl";
in {
  systemd.services.request-log-schema = {
    description = "Create the HAProxy request log tables in ClickHouse";
    wantedBy = ["multi-user.target"];
    after = ["clickhouse.service"];
    requires = ["clickhouse.service"];
    # Re-run when the SQL changes
    restartTriggers = [./request-log/schema.sql];

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };

    script = ''
      ${client} --multiquery < ${./request-log/schema.sql}

      # The first load, as the timer only reloads every week
      if [ "$(${client} --query 'SELECT count() FROM haproxy.networks')" = 0 ]; then
        ${systemctl} start --no-block request-log-networks
      fi
    '';
  };

  systemd.services.request-log-networks = {
    description = "Reload the IP-to-network table of the HAProxy request log";
    after = ["request-log-schema.service" "network-online.target"];
    wants = ["network-online.target"];
    serviceConfig.Type = "oneshot";

    script = "${client} --multiquery < ${./request-log/networks.sql}";
  };

  systemd.timers.request-log-networks = {
    wantedBy = ["timers.target"];
    timerConfig = {
      OnCalendar = "weekly";
      Persistent = true;
    };
  };
}
