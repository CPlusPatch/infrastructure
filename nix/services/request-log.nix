# Sends every request HAProxy logs to ClickHouse on freeman (see request-log-db.nix)
{config, ...}: let
  syslogAddress = "127.0.0.1:5140";
in {
  modules.databases.clickhouse.vector = {
    password = config.sops.secrets."clickhouse/vector_password";
    # The table's network columns are filled with dictGet on insert
    grants = ["GRANT INSERT ON haproxy.requests" "GRANT dictGet ON haproxy.network_dict"];
  };

  modules.haproxy.requestLog = syslogAddress;

  services.vector = {
    enable = true;

    settings = {
      # Vector doesn't interpolate environment variables, so secrets come from systemd credentials
      secret.credentials = {
        type = "directory";
        path = "/run/credentials/vector.service";
        remove_trailing_whitespace = true;
      };

      sources.haproxy = {
        type = "syslog";
        mode = "udp";
        address = syslogAddress;
      };

      transforms.requests = {
        type = "remap";
        inputs = ["haproxy"];
        # Events that fail to parse are dropped
        drop_on_error = true;
        source = ''
          # HAProxy's own messages, like servers going down, reach the same log target
          if !starts_with(string!(.message), "{") { abort }
          msg =object!(parse_json!(.message))

          # HAProxy logs -1 for a request without a response, which the unsigned columns reject
          status = to_int!(msg.status)
          if status < 0 { status = 0 }
          bytes = to_int!(msg.bytes)
          if bytes < 0 { bytes = 0 }
          duration_ms = to_int!(msg.duration_ms)
          if duration_ms < 0 { duration_ms = 0 }

          . = {
            "time": from_unix_timestamp!(to_int!(msg.time), unit: "milliseconds"),
            "ip": ip_to_ipv6!(string!(msg.ip)),
            "host": string!(msg.host),
            "method": string!(msg.method),
            "path": string!(msg.path),
            "status": status,
            "backend": string!(msg.backend),
            "user_agent": string!(msg.user_agent),
            "bytes": bytes,
            "duration_ms": duration_ms,
            "tls_version": string!(msg.tls_version),
          }
        '';
      };

      sinks.clickhouse = {
        type = "clickhouse";
        inputs = ["requests"];
        endpoint = "http://${config.modules.databases.clickhouse.vector.address}";
        database = "haproxy";
        table = "requests";
        skip_unknown_fields = true;
        date_time_best_effort = true;
        auth = {
          strategy = "basic";
          user = "vector";
          password = "SECRET[credentials.clickhouse_password]";
        };
        batch.timeout_secs = 10;
      };
    };
  };

  # faithplate runs many services
  systemd.services.vector.serviceConfig = {
    LoadCredential = "clickhouse_password:${config.sops.secrets."clickhouse/vector_password".path}";
    MemoryHigh = "150M";
    MemoryMax = "250M";
  };
}
