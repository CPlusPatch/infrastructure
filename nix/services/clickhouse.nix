{
  config,
  lib,
  infra,
  nodes,
  ...
}: let
  # Users declared by the services on every node
  users = lib.foldl' (all: node: all // node.config.modules.databases.clickhouse) {} (lib.attrValues nodes);

  grantsXml = grants: "\n  <grants>\n${lib.concatMapStringsSep "\n" (grant: "    <query>${grant}</query>") grants}\n  </grants>";

  userXml = name: user: ''
    <${name}>
      <password>${config.sops.placeholder.${user.password.name}}</password>
      <networks>
        <ip>${user.client}</ip>
      </networks>
      <profile>default</profile>
      <quota>default</quota>${lib.optionalString (user.grants != []) (grantsXml user.grants)}
    </${name}>'';

  # Indented to sit inside <users>
  usersXml = lib.replaceStrings ["\n"] ["\n    "] (lib.concatStringsSep "\n" (lib.mapAttrsToList userXml users));
in {
  modules.endpoints = {
    clickhouse.port = 8123;
    clickhouse-metrics = {
      port = 9363;
      metrics.job = "clickhouse";
    };
  };

  services.clickhouse = {
    enable = true;

    serverConfig = {
      # Localhost for clickhouse-client on freeman, which is all the default user can use
      listen_host = ["::1" "127.0.0.1" infra.ips.freeman];
      http_port = config.modules.endpoints.clickhouse.port;

      # Collected every second by default, a good part of ClickHouse's CPU use while idle.
      # Prometheus scrapes them every 15 seconds anyway
      asynchronous_metrics_update_period_s = 60;
      # freeman's 4 GiB of RAM are shared with every other database
      max_server_memory_usage = 1024 * 1024 * 1024;

      # Scraped by Prometheus
      prometheus = {
        endpoint = "/metrics";
        port = config.modules.endpoints.clickhouse-metrics.port;
        metrics = true;
        events = true;
        asynchronous_metrics = true;
      };
    };
  };

  # Services get their own password-protected users, and the passwordless default user
  # is only usable locally (e.g. clickhouse-client on freeman)
  sops.templates."clickhouse-users.xml" = {
    path = "/etc/clickhouse-server/users.d/users.xml";
    owner = "clickhouse";
    content = ''
      <clickhouse>
        <users>
          <default>
            <networks replace="replace">
              <ip>::1</ip>
              <ip>127.0.0.1</ip>
            </networks>
          </default>
          ${usersXml}
        </users>
      </clickhouse>
    '';
  };

  environment.etc = {
    "clickhouse-server/config.d/logs.xml" = {
      text = ''
        <clickhouse>
          <logger>
              <level>warning</level>
              <console>true</console>
          </logger>

          <query_log replace="1">
              <database>system</database>
              <table>query_log</table>
              <flush_interval_milliseconds>7500</flush_interval_milliseconds>
              <engine>
                  ENGINE = MergeTree
                  PARTITION BY event_date
                  ORDER BY (event_time)
                  TTL event_date + interval 30 day
                  SETTINGS ttl_only_drop_parts=1
              </engine>
          </query_log>

          <!-- Stops unnecessary logging -->
          <metric_log remove="remove" />
          <asynchronous_metric_log remove="remove" />
          <query_thread_log remove="remove" />
          <text_log remove="remove" />
          <trace_log remove="remove" />
          <session_log remove="remove" />
          <part_log remove="remove" />
        </clickhouse>
      '';
    };
    # logging queries causes storage to grow VERY quickly and is useless anyway
    "clickhouse-server/users.d/disable-logging-query.xml" = {
      text = ''
        <clickhouse>
          <profiles>
            <default>
              <log_queries>0</log_queries>
              <log_query_threads>0</log_query_threads>
            </default>
          </profiles>
        </clickhouse>
      '';
    };
    "clickhouse-server/config.d/low-resources.xml" = {
      text = ''
        <!-- https://clickhouse.com/docs/en/operations/tips#using-less-than-16gb-of-ram -->
        <clickhouse>
            <!--
            https://clickhouse.com/docs/en/operations/server-configuration-parameters/settings#mark_cache_size -->
            <mark_cache_size>268435456</mark_cache_size>

            <profiles>
                <default>
                    <!-- https://clickhouse.com/docs/en/operations/settings/settings#max_threads -->
                    <max_threads>1</max_threads>
                    <!-- https://clickhouse.com/docs/en/operations/settings/settings#max_block_size -->
                    <max_block_size>8192</max_block_size>
                    <!-- https://clickhouse.com/docs/en/operations/settings/settings#max_download_threads -->
                    <max_download_threads>1</max_download_threads>
                    <!--
                    https://clickhouse.com/docs/en/operations/settings/settings#input_format_parallel_parsing -->
                    <input_format_parallel_parsing>0</input_format_parallel_parsing>
                    <!--
                    https://clickhouse.com/docs/en/operations/settings/settings#output_format_parallel_formatting -->
                    <output_format_parallel_formatting>0</output_format_parallel_formatting>
                </default>
            </profiles>
        </clickhouse>
      '';
    };
  };

  services.backups.jobs.clickhouse.source = "/var/lib/clickhouse";
}
