{
  config,
  lib,
  pkgs,
  ...
}: let
  strictTls12Cipher = "ECDHE-ECDSA-AES256-GCM-SHA384";
in {
  mailserver = {
    enable = true;
    fqdn = "${config.networking.hostName}.infra.cpluspatch.com";
    domains = ["cpluspatch.com"];
    stateVersion = 5;

    # Publish a new selector's TXT record before adding it here, or rspamd signs with a key receivers can't find.
    # Generate its key in /var/dkim by hand with rspamadm dkim_keygen. RSA 3072 is the CNSA 1.0 minimum
    dkim.domains."cpluspatch.com".selectors.s202612 = {
      keyType = "rsa";
      keyLength = 3072;
    };

    # Use Let's Encrypt certificates
    x509.useACMEHost = config.mailserver.fqdn;

    accounts = {
      "jesse.wierzbinski@cpluspatch.com" = {
        # nix-shell -p mkpasswd --run 'mkpasswd -sm bcrypt'
        hashedPassword = "$2b$05$eugDzraTpV833FCaoJrZt.RJdeFrotOn7sSHkozw5vo8H6Hwp9z7K";
        aliases = ["postmaster@cpluspatch.com" "contact@cpluspatch.com" "@cpluspatch.com"];
      };
      "cloud@cpluspatch.com" = {
        hashedPassword = "$2b$05$WzQ2/O96Awk9kFomIdXLw.680ut/0Q1Dn.TAzHU8w0j/R6/1tdLje";
      };
      "auth@cpluspatch.com" = {
        hashedPassword = "$2b$05$6px1d7Wxh2Sl3EdI3AO8UuARNtHPUKOCbGUTKjCxKq3bQ6lmPvOLe";
      };
    };

    # ClamAV holds ~1 GB of signatures in memory, and rspamd already filters spam
    virusScanning = false;

    fullTextSearch = {
      enable = false;
      # Index new emails as they arrive
      autoIndex = true;
    };

    # Set hierarchy separator to / as recommended by dovecot
    hierarchySeparator = "/";

    listeners = {
      imap.enable = true;
      imaps.enable = true;
      # Disable POP3 (it's old and not used much)
      pop3.enable = false;
      pop3s.enable = false;
      submission.enable = true;
      submissions.enable = true;
      # For client-side filtering. Opens port 4190
      manageSieve.enable = true;
    };
  };

  # The groups file and cipher grades are shared by the SMTP server and the outbound client,
  # so outbound keeps broad lists to avoid deferred DANE mail or plaintext, ranked after the strict ones
  services.postfix.settings.main = {
    tls_config_file = lib.mkForce ((pkgs.formats.iniWithGlobalSection {}).generate "postfix-openssl.cnf" {
      globalSection.postfix = "postfix_settings";
      sections = {
        postfix_settings.ssl_conf = "postfix_ssl_settings";
        postfix_ssl_settings.system_default = "baseline_postfix_settings";
        baseline_postfix_settings = {
          Ciphersuites = "TLS_AES_256_GCM_SHA384:TLS_AES_128_GCM_SHA256:TLS_CHACHA20_POLY1305_SHA256";
          # OpenSSL picks from the first "/" tuple the peer supports, "*" marks the client's key shares
          Groups = "SecP384r1MLKEM1024:*X25519MLKEM768:secp384r1 / *X25519:P-256";
        };
      };
    });
    tls_preempt_cipherlist = lib.mkForce true;
    tls_high_cipherlist = lib.mkForce strictTls12Cipher;
    tls_medium_cipherlist = "ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305";
    smtp_tls_ciphers = lib.mkForce "medium";
    smtp_tls_mandatory_ciphers = lib.mkForce "medium";
  };

  services.dovecot2.settings = {
    ssl_curve_list = lib.mkForce "SecP384r1MLKEM1024:X25519MLKEM768:secp384r1";
    ssl_cipher_list = lib.mkForce strictTls12Cipher;
    ssl_cipher_suites = "TLS_AES_256_GCM_SHA384";
  };

  services.rspamd = {
    enable = true;
    workers.controller = {
      bindSockets = [
        {
          socket = "/run/rspamd/worker-controller.sock";
          # Owned by the rspamd user and group, HAProxy reaches it through group membership
          mode = "0660";
        }
      ];
    };
    # Tune spam filtering
    extraConfig = ''
      actions {
        reject = 15;        # Reject when score is higher than 15
        add_header = 6;     # Add header when reaching this score
        greylist = 4;       # Apply greylisting when reaching this score
      }
    '';

    locals = {
      # Appended to the module's redis cache setting. Too little mail reaches Junk by hand for Bayes
      # to train, so it also learns from clear verdicts: rejects score 15 and up, signed mail below 0
      "classifier-bayes.conf".text = ''
        autolearn {
          spam_threshold = 12.0;
          ham_threshold = -3.0;
          check_balance = true;
          min_balance = 0.9;
        }
      '';

      # French senders' tracking links trip it (Pickup, Crous, BoursoBank), 4 by default
      "phishing_group.conf".text = ''
        symbols {
          "PHISHING" { weight = 2.0; }
        }
      '';
    };
  };

  # HAProxy needs access to the controller socket
  users.users.${config.services.haproxy.user}.extraGroups = [config.services.rspamd.group];

  services.backups.jobs = {
    mail.source = config.mailserver.storage.path;
    mail-dkim.source = config.mailserver.dkim.keyDirectory;
  };

  modules.haproxy.vhosts.rspamd = {
    domain = "rspamd.cpluspatch.com";
    server = "unix@/run/rspamd/worker-controller.sock";
    extraRules = ''
      http-request auth if is_rspamd !{ http_auth(credentials) }
    '';
  };
}
