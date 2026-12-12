# Secrets by sops file, and the hosts each file is encrypted for. `nix flake check` compares
# this with the files and .sops.yaml, see docs/secrets.md#checks
{
  # Backups
  common = {
    hosts = ["eli" "faithplate" "freeman"];
    secrets = [
      "backups/passphrase"
      "s3/backups/access_key_id"
      "s3/backups/secret_key"
      "sftp/backup_private_key"
    ];
  };

  # Used by services on faithplate and the databases they connect to on freeman
  faithplate-freeman = {
    hosts = ["faithplate" "freeman"];
    secrets = [
      "clickhouse/grafana_password"
      "clickhouse/plausible_password"
      "clickhouse/vector_password"
      "postgresql/grafana"
      "postgresql/immich"
      "postgresql/keycloak"
      "postgresql/mautrix-signal"
      "postgresql/nextcloud"
      "postgresql/plausible"
      "postgresql/sharkey"
      "postgresql/synapse"
      "postgresql/vaultwarden"
      "postgresql/versia"
      "postgresql/verso"
      "redis/immich"
      "redis/sharkey"
      "redis/synapse"
      "redis/versia"
      "wireguard/psk/faithplate-freeman"
    ];
  };

  # WireGuard pre-shared keys of eli's links
  eli-faithplate = {
    hosts = ["eli" "faithplate"];
    secrets = ["wireguard/psk/eli-faithplate"];
  };

  eli-freeman = {
    hosts = ["eli" "freeman"];
    secrets = ["wireguard/psk/eli-freeman"];
  };

  faithplate = {
    hosts = ["faithplate"];
    secrets = [
      "acme/cloudflare_dns_token"
      "disks/fs-01b"
      "grafana/secret_key"
      "keycloak/grafana"
      "keycloak/synapse"
      "keycloak/versia"
      "keycloak/verso"
      "nextcloud/secret"
      "ntfy/admin_password_hash"
      "plausible/secret_key_base"
      "s3/nextcloud/secret_key"
      "s3/versia/access_key_id"
      "s3/versia/secret_key"
      "s3/verso/access_key_id"
      "s3/verso/secret_key"
      "synapse/as_token"
      "synapse/form_secret"
      "synapse/hs_token"
      "synapse/macaroon_secret_key"
      "synapse/pickle_key"
      "synapse/registration_shared_secret"
      "synapse/signing_key"
      "synapse/ssap_secret"
      "versia/authentication_key"
      "versia/instance_private_key"
      "versia/instance_public_key"
      "versia/sonic_password"
      "versia/vapid_private_key"
      "versia/vapid_public_key"
      "wireguard/private_key"
      "wireguard/psk/caroline-faithplate"
      "wireguard/psk/faithplate-kleiner"
    ];
  };

  freeman = {
    hosts = ["freeman"];
    secrets = [
      "ntfy/topic"
      "pgbackrest/repo1_cipher_pass"
      "pgbackrest/repo2_cipher_pass"
      "postgresql/root"
      "wireguard/private_key"
      "wireguard/psk/caroline-freeman"
      "wireguard/psk/freeman-kleiner"
    ];
  };

  eli = {
    hosts = ["eli"];
    secrets = [
      "garage/rpc_secret"
      "minecraft/rcon_password"
      "wireguard/private_key"
      "wireguard/psk/caroline-eli"
      "wireguard/psk/eli-kleiner"
    ];
  };
}
