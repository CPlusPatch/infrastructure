# Monitoring: Prometheus, blackbox probes and Alertmanager, alerting to ntfy
{
  config,
  lib,
  infra,
  nodes,
  ...
}: let
  inherit (infra) ips;
  cfg = config.services.prometheus;
  faithplate = nodes.faithplate.config;
  redisInstances = lib.foldl' (all: node: all // node.config.modules.databases.redis) {} (lib.attrValues nodes);
  minecraftPort = nodes.eli.config.modules.endpoints.minecraft.port;
  mailHost = faithplate.mailserver.fqdn;

  # Mesh peers probed through SSH. caroline is a laptop, so it isn't
  meshPeers = ["kleiner"];

  # Each probe opens a connection (most with a TLS handshake), so probe less often than the
  # default 15s scrape interval
  probeInterval = "20s";

  # Probes through the blackbox exporter, labelled by target
  blackboxRelabel = [
    {
      source_labels = ["__address__"];
      target_label = "__param_target";
    }
    {
      source_labels = ["__param_target"];
      target_label = "instance";
      regex = "(?:https://)?(.*)";
    }
    {
      target_label = "__address__";
      replacement = "127.0.0.1:${toString cfg.exporters.blackbox.port}";
    }
  ];

  # Redis servers, scraped through the exporter's multi-target endpoint
  redisTargets = lib.mapAttrsToList (name: server: "redis://[${server.bind}]:${toString server.port}") (
    lib.filterAttrs (name: server: server.enable) config.services.redis.servers
  );

  # HTTPS services on faithplate, from its HAProxy vhosts
  probedDomains = lib.sort lib.lessThan (
    lib.mapAttrsToList (name: vhost: vhost.domain) faithplate.modules.haproxy.vhosts
    ++ ["matrix.cpluspatch.dev"]
  );

  # ntfy formats Alertmanager's webhook payload with these templates. The topic is secret
  ntfyTemplates = {
    tpl = "yes";
    t = ''{{if eq .status "resolved"}}✅ Resolved: {{.commonLabels.alertname}}{{else}}{{if eq .commonLabels.severity "critical"}}🚨{{else}}⚠️{{end}} {{.commonLabels.alertname}}{{if gt (len .alerts) 1}} ({{len .alerts}}){{end}}{{end}}'';
    m =
      ''{{range .alerts}}{{if eq .status "resolved"}}✓{{else}}•{{end}} {{.annotations.summary}}{{if .annotations.description}}''
      + "\n  "
      + ''{{.annotations.description}}{{end}}''
      + "\n"
      + ''{{end}}'';
    p = ''{{if eq .status "resolved"}}2{{else if eq .commonLabels.severity "critical"}}5{{else}}3{{end}}'';
  };
  ntfyQuery = lib.concatStringsSep "&" (lib.mapAttrsToList (k: v: "${k}=${lib.escapeURL v}") ntfyTemplates);

  rules = import ./prometheus/rules.nix;

  # Endpoints with `metrics` on every node, one job each. Labelled by host name instead of address
  scraped = lib.concatLists (lib.mapAttrsToList (
      host: node:
        map (endpoint: {inherit host endpoint;}) (lib.filter (endpoint: endpoint.metrics != null) (lib.attrValues node.config.modules.endpoints))
    )
    nodes);

  metricsJobs = lib.mapAttrsToList (job: targets: {
    job_name = job;
    static_configs =
      map (target: {
        targets = [target.endpoint.address];
        labels = {instance = target.host;} // target.endpoint.metrics.labels;
      })
      targets;
  }) (lib.groupBy (target: target.endpoint.metrics.job) scraped);
in {
  modules.endpoints.prometheus = {
    port = cfg.port;
    clients = ["caroline" "kleiner"];
  };

  sops.templates."alertmanager.env".content = ''
    NTFY_TOPIC=${config.sops.placeholder."ntfy/topic"}
  '';

  services.prometheus = {
    enable = true;

    globalConfig = {
      scrape_interval = "15s";
      evaluation_interval = "15s";
    };

    retentionTime = "90d";
    extraFlags = ["--storage.tsdb.retention.size=5GB"];

    # The first jobs are generated from the endpoints' `metrics`
    scrapeConfigs =
      metricsJobs
      ++ [
        {
          job_name = "postgres";
          # The exporter's queries (pg_stat_statements most of all) load PostgreSQL
          scrape_interval = "60s";
          static_configs = [
            {
              targets = ["localhost:${toString cfg.exporters.postgres.port}"];
              labels.instance = "freeman";
            }
          ];
        }
        {
          job_name = "redis";
          metrics_path = "/scrape";
          static_configs = [{targets = redisTargets;}];
          relabel_configs = [
            {
              source_labels = ["__address__"];
              target_label = "__param_target";
            }
            {
              source_labels = ["__param_target"];
              target_label = "instance";
            }
            {
              target_label = "__address__";
              replacement = "127.0.0.1:${toString cfg.exporters.redis.port}";
            }
          ];
        }
        {
          job_name = "blackbox-https";
          scrape_interval = probeInterval;
          metrics_path = "/probe";
          params.module = ["https"];
          static_configs = [{targets = map (domain: "https://${domain}") probedDomains;}];
          relabel_configs = blackboxRelabel;
        }
        {
          job_name = "blackbox-tcp";
          scrape_interval = probeInterval;
          metrics_path = "/probe";
          params.module = ["tcp"];
          static_configs = [{targets = ["mc.cpluspatch.com:${toString minecraftPort}"];}];
          relabel_configs = blackboxRelabel;
        }
        {
          job_name = "blackbox-mesh";
          scrape_interval = probeInterval;
          metrics_path = "/probe";
          params.module = ["tcp"];
          static_configs =
            map (peer: {
              targets = ["[${infra.mesh.${peer}}]:22"];
              labels.instance = peer;
            })
            meshPeers;
          relabel_configs = [
            {
              source_labels = ["__address__"];
              target_label = "__param_target";
            }
            {
              target_label = "__address__";
              replacement = "127.0.0.1:${toString cfg.exporters.blackbox.port}";
            }
          ];
        }
        {
          # Submission and IMAP over TLS, which also checks the mail certificate
          job_name = "blackbox-tls";
          scrape_interval = probeInterval;
          metrics_path = "/probe";
          params.module = ["tls"];
          static_configs = [{targets = ["${mailHost}:465" "${mailHost}:993"];}];
          relabel_configs = blackboxRelabel;
        }
        {
          # Incoming mail. Over the mesh, as Hetzner can block outgoing port 25
          job_name = "blackbox-smtp";
          scrape_interval = probeInterval;
          metrics_path = "/probe";
          params.module = ["smtp_starttls"];
          static_configs = [
            {
              targets = ["[${ips.faithplate}]:25"];
              labels.instance = "${mailHost}:25";
            }
          ];
          relabel_configs = [
            {
              source_labels = ["__address__"];
              target_label = "__param_target";
            }
            {
              target_label = "__address__";
              replacement = "127.0.0.1:${toString cfg.exporters.blackbox.port}";
            }
          ];
        }
      ];

    rules = [(builtins.toJSON {groups = rules;})];

    alertmanagers = [
      {
        static_configs = [{targets = ["127.0.0.1:${toString cfg.alertmanager.port}"];}];
      }
    ];

    alertmanager = {
      enable = true;
      listenAddress = "127.0.0.1";
      environmentFile = config.sops.templates."alertmanager.env".path;

      configuration = {
        route = {
          receiver = "ntfy";
          group_by = ["alertname"];
          group_wait = "30s";
          group_interval = "5m";
          repeat_interval = "12h";
        };

        # Don't report everything else on a host that is down
        inhibit_rules = [
          {
            source_matchers = [''alertname="HostDown"''];
            target_matchers = [''alertname!="HostDown"''];
            equal = ["instance"];
          }
        ];

        receivers = [
          {
            name = "ntfy";
            webhook_configs = [
              {
                # Substituted by envsubst when Alertmanager starts
                url = "https://ntfy.sh/\${NTFY_TOPIC}?${ntfyQuery}";
                send_resolved = true;
              }
            ];
          }
        ];
      };
    };

    exporters = {
      redis = {
        enable = true;
        listenAddress = "127.0.0.1";
        # Passwords by Redis URL, for the multi-target endpoint
        extraFlags = ["--redis.password-file=%d/passwords"];
      };

      postgres = {
        enable = true;
        runAsLocalSuperUser = true;
        # The 50 most expensive queries, from pg_stat_statements (see postgresql.nix)
        extraFlags = [
          "--collector.stat_statements"
          "--collector.stat_statements.include_query"
          "--collector.stat_statements.limit=50"
        ];
      };

      blackbox = {
        enable = true;
        listenAddress = "127.0.0.1";
        configFile = builtins.toFile "blackbox.yml" (builtins.toJSON {
          modules = {
            https = {
              prober = "http";
              timeout = "10s";
              http = {
                # Only checks that the service answers: redirects and auth prompts are fine,
                # HAProxy errors (5xx) and connection failures are not
                no_follow_redirects = true;
                valid_status_codes = [200 201 204 301 302 303 307 308 401 403 404 405];
                fail_if_not_ssl = true;
              };
            };
            tcp = {
              prober = "tcp";
              timeout = "10s";
            };
            tls = {
              prober = "tcp";
              timeout = "10s";
              tcp.tls = true;
            };
            smtp_starttls = {
              prober = "tcp";
              timeout = "10s";
              tcp = {
                tls_config.server_name = mailHost;
                query_response = [
                  {expect = "^220 ";}
                  {send = "EHLO prober\r";}
                  {expect = "^250[ -]STARTTLS";}
                  {send = "STARTTLS\r";}
                  {expect = "^220 ";}
                  {starttls = true;}
                  {send = "EHLO prober\r";}
                  {expect = "^250 ";}
                  {send = "QUIT\r";}
                ];
              };
            };
          };
        });
      };
    };
  };

  sops.templates."redis-exporter-passwords.json" = {
    # LoadCredential copies the file only when the exporter starts
    restartUnits = ["prometheus-redis-exporter.service"];
    content = builtins.toJSON (
      lib.mapAttrs' (name: server: {
        name = "redis://[${server.bind}]:${toString server.port}";
        value = config.sops.placeholder.${redisInstances.${name}.password.name};
      })
      (lib.filterAttrs (name: server: server.enable) config.services.redis.servers)
    );
  };

  # The exporter runs with a dynamic user, so it gets the file as a credential
  systemd.services.prometheus-redis-exporter.serviceConfig.LoadCredential = "passwords:${config.sops.templates."redis-exporter-passwords.json".path}";

  # Prometheus' data isn't backed up: compaction rewrites its blocks every day, which would add
  # ~300 MB per repository per day of metrics that are only useful while recent
}
