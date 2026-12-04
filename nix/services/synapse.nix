{
  config,
  lib,
  infra,
  ...
}: {
  modules.endpoints.synapse-metrics = {
    port = 9000;
    metrics = {
      job = "synapse";
      # Labels expected by Synapse's official dashboard
      labels = {
        instance = "cpluspatch.dev";
        job = "master";
        index = "1";
      };
    };
  };

  modules.databases = {
    postgresql = {
      synapse = {
        password = config.sops.secrets."postgresql/synapse";
        # Synapse refuses databases that aren't C collated, which ensureDatabases can't create
        collation = "C";
      };
      mautrixsignal.password = config.sops.secrets."postgresql/mautrix-signal";
    };
    redis.synapse = {
      port = 6384;
      password = config.sops.secrets."redis/synapse";
    };
  };

  # Make secrets accessible to Synapse
  sops = {
    secrets = {
      "synapse/registration_shared_secret".owner = "matrix-synapse";
      "synapse/signing_key".owner = "matrix-synapse";
      "synapse/form_secret".owner = "matrix-synapse";
      "synapse/macaroon_secret_key".owner = "matrix-synapse";
      "synapse/ssap_secret".owner = "matrix-synapse";
      "synapse/as_token".owner = "mautrix-signal";
      "synapse/hs_token".owner = "mautrix-signal";
      "synapse/pickle_key".owner = "mautrix-signal";
      "redis/synapse".owner = "matrix-synapse";
      "keycloak/synapse".owner = "matrix-synapse";
    };

    templates = {
      "synapse/extra-config.yaml" = {
        content = ''
          modules:
            - module: shared_secret_authenticator.SharedSecretAuthProvider
              config:
                shared_secret: ${config.sops.placeholder."synapse/ssap_secret"}
                m_login_password_support_enabled: false
        '';
        owner = "matrix-synapse";
      };
      "synapse/pgpass" = {
        # Any host, as the colons of an IPv6 address would need escaping
        content = ''
          *:*:${config.services.matrix-synapse.settings.database.args.database}:${config.services.matrix-synapse.settings.database.args.user}:${config.sops.placeholder."postgresql/synapse"}
        '';
        owner = "matrix-synapse";
      };
    };
  };

  services.matrix-synapse = {
    enable = true;

    extras = ["oidc"];
    plugins = with config.services.matrix-synapse.package.plugins; [
      matrix-synapse-shared-secret-auth
      matrix-synapse-s3-storage-provider
    ];

    extraConfigFiles = [
      config.sops.templates."synapse/extra-config.yaml".path
    ];

    settings = {
      database.args = {
        user = "synapse";
        database = "synapse";
        host = config.modules.databases.postgresql.synapse.host;
        passfile = config.sops.templates."synapse/pgpass".path;
      };

      redis = {
        enabled = true;
        inherit (config.modules.databases.redis.synapse) host port;
        password_path = config.sops.secrets."redis/synapse".path;
      };

      enable_metrics = true;
      enable_registration = false;
      registration_requires_token = true;
      enable_registration_without_verification = true;
      max_upload_size = "100M";
      # Media cached from other servers is fetched again if needed. Local media is kept
      media_retention.remote_media_lifetime = "90d";
      # Disabled because it fucks up performance
      presence.enabled = false;
      public_baseurl = "https://matrix.cpluspatch.dev";
      server_name = "cpluspatch.dev";
      serve_server_wellknown = false;

      signing_key_path = config.sops.secrets."synapse/signing_key".path;
      registration_shared_secret_path = config.sops.secrets."synapse/registration_shared_secret".path;
      form_secret_path = config.sops.secrets."synapse/form_secret".path;
      macaroon_secret_key_path = config.sops.secrets."synapse/macaroon_secret_key".path;

      listeners = [
        {
          bind_addresses = [
            "127.0.0.1"
          ];
          port = 8008;
          resources = [
            {
              names = [
                "client"
              ];
            }
            {
              names = [
                "federation"
              ];
            }
          ];
          tls = false;
          type = "http";
          x_forwarded = true;
        }
        {
          bind_addresses = [
            "127.0.0.1"
            "${infra.ips.faithplate}"
          ];
          resources = [
            {
              names = [
                "metrics"
              ];
            }
          ];
          tls = false;
          port = config.modules.endpoints.synapse-metrics.port;
          type = "metrics";
        }
      ];

      oidc_providers = [
        {
          idp_id = "cpluspatch-id";
          idp_name = "CPlusPatch ID";
          idp_icon = "mxc://cpluspatch.dev/OZgyfGbULQiWtyMWqXsvMpmm";
          discover = true;
          issuer = "https://id.cpluspatch.com/realms/default";
          client_id = "synapse";
          client_secret_path = config.sops.secrets."keycloak/synapse".path;
          scopes = ["openid" "profile"];
          user_mapping_provider.config = {
            localpart_template = "{{ user.preferred_username }}";
            display_name_template = "{{ user.name }}";
          };
        }
      ];
    };
  };

  # Allows the prometheus performance metrics to be collected
  # nixpkgs defaults it to "invisible", which doesn't let prometheus scrape it
  systemd.services.matrix-synapse.serviceConfig.ProcSubset = lib.mkForce "all";

  sops.templates."mautrix-signal/environment.env" = {
    content = ''
      MAUTRIX_SIGNAL_BRIDGE_LOGIN_SHARED_SECRET=${config.sops.placeholder."synapse/ssap_secret"}
      MAUTRIX_SIGNAL_BRIDGE_HS_TOKEN=${config.sops.placeholder."synapse/hs_token"}
      MAUTRIX_SIGNAL_BRIDGE_AS_TOKEN=${config.sops.placeholder."synapse/as_token"}
      MAUTRIX_SIGNAL_BRIDGE_PICKLE_KEY=${config.sops.placeholder."synapse/pickle_key"}
      MAUTRIX_SIGNAL_BRIDGE_POSTGRES_PASSWORD=${config.sops.placeholder."postgresql/mautrix-signal"}
    '';
    owner = "mautrix-signal";
  };

  services.mautrix-signal = {
    enable = true;
    environmentFile = config.sops.templates."mautrix-signal/environment.env".path;

    settings = {
      appservice = rec {
        bot = {
          displayname = "Signal Bridge Bot";
          username = "signalbot";
        };
        hostname = "127.0.0.1";
        hs_token = "$MAUTRIX_SIGNAL_BRIDGE_HS_TOKEN";
        as_token = "$MAUTRIX_SIGNAL_BRIDGE_AS_TOKEN";
        id = "signal";
        port = 29328;
        address = "http://localhost:${builtins.toString port}";
        username_template = "signal_{{.}}";
      };
      bridge = {
        command_prefix = "!signal";
        permissions = {
          "*" = "relay";
          "${config.services.matrix-synapse.settings.server_name}" = "relay";
          "@jesse:${config.services.matrix-synapse.settings.server_name}" = "admin";
        };
        relay = {
          enabled = false;
        };
      };
      database = {
        type = "postgres";
        uri = "postgres://mautrixsignal:$MAUTRIX_SIGNAL_BRIDGE_POSTGRES_PASSWORD@${config.modules.databases.postgresql.mautrixsignal.address}/mautrixsignal?sslmode=disable";
      };
      direct_media = {
        enabled = false;
      };
      double_puppet = {
        secrets = {};
        servers = {};
      };
      encryption = {
        allow = true;
        default = true;
        pickle_key = "$MAUTRIX_SIGNAL_BRIDGE_PICKLE_KEY";
      };
      homeserver = {
        address = "http://localhost:${builtins.toString (builtins.head config.services.matrix-synapse.settings.listeners).port}";
        domain = config.services.matrix-synapse.settings.server_name;
        async_media = true;
      };
      logging = {
        min_level = "info";
        writers = [
          {
            format = "pretty-colored";
            time_format = " ";
            type = "stdout";
          }
        ];
      };
      network = {
        displayname_template = "{{or .ProfileName .PhoneNumber \"Unknown user\"}}";
        use_contact_avatars = true;
      };
      provisioning = {
        shared_secret = "$MAUTRIX_SIGNAL_BRIDGE_LOGIN_SHARED_SECRET";
      };
      public_media = {
        enabled = false;
      };
    };
  };

  modules.haproxy.acls.synapse = ''
    acl is_synapse_domain hdr_reg(host) -i \bmatrix\.cpluspatch\.dev\b
    use_backend synapse if is_synapse_domain
    use_backend matrix-well-known-client if { hdr(host) -i cpluspatch.dev } { path_beg /.well-known/matrix/client }
    use_backend matrix-well-known-server if { hdr(host) -i cpluspatch.dev } { path_beg /.well-known/matrix/server }
  '';

  modules.haproxy.backends.synapse = ''
    backend synapse
      server synapse 127.0.0.1:${toString (builtins.head config.services.matrix-synapse.settings.listeners).port}
  '';

  modules.haproxy.backends.matrix-well-known-client = ''
    backend matrix-well-known-client
      http-after-response set-header Access-Control-Allow-Origin "*"
      http-after-response set-header Access-Control-Allow-Methods "GET, POST, PUT, DELETE, OPTIONS"
      http-after-response set-header Access-Control-Allow-Headers "Origin, X-Requested-With, Content-Type, Accept, Authorization"
      http-request return status 200 content-type application/json string '{"m.homeserver":{"base_url":"https://matrix.cpluspatch.dev"}}'
  '';

  modules.haproxy.backends.matrix-well-known-server = ''
    backend matrix-well-known-server
      http-after-response set-header Access-Control-Allow-Origin "*"
      http-after-response set-header Access-Control-Allow-Methods "GET, POST, PUT, DELETE, OPTIONS"
      http-after-response set-header Access-Control-Allow-Headers "Origin, X-Requested-With, Content-Type, Accept, Authorization"
      http-request return status 200 content-type application/json string '{"m.server":"matrix.cpluspatch.dev:443"}'
  '';

  modules.haproxy.httpsDomains = ["matrix.cpluspatch.dev" "cpluspatch.dev"];

  services.backups.jobs.synapse.source = "/var/lib/matrix-synapse";
}
