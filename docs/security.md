# Security

The cryptography these hosts use. Where there's a choice, it follows CNSA 2.0: post-quantum or hybrid key exchange, AES-256, and P-384 rather than 256-bit curves.

## TLS

HAProxy serves HTTPS (`nix/modules/haproxy.nix`). Dovecot serves IMAP and Postfix serves SMTP (`nix/services/mail.nix`).

|                | HTTPS, IMAP                                             | SMTP                                                                        |
| -------------- | ------------------------------------------------------- | --------------------------------------------------------------------------- |
| Versions       | TLS 1.2, 1.3                                            | TLS 1.2, 1.3                                                                |
| Key exchange   | `SecP384r1MLKEM1024`<br>`X25519MLKEM768`<br>`secp384r1` | The same, then `X25519` and `P-256`                                         |
| TLS 1.3 suites | `TLS_AES_256_GCM_SHA384`                                | The same, then AES-128 and ChaCha20                                         |
| TLS 1.2 suites | `ECDHE-ECDSA-AES256-GCM-SHA384`                         | The same when receiving. Also RSA, AES-128 and ChaCha20 suites when sending |

`X25519MLKEM768` is the only post-quantum group browsers offer, so it stays even though its classical half is a 256-bit curve.

Postfix uses one set of groups and TLS 1.3 suites for receiving and sending, and many mail servers lack P-384. A failed handshake means deferred or plaintext mail, so Postfix also accepts the weaker options. It ranks them last, so a peer that supports the stricter option gets it.

When sending, Postfix uses DANE: if the receiving domain publishes TLSA records signed with DNSSEC, Postfix requires TLS and a certificate that matches them. Every host resolves through a local Unbound that validates DNSSEC (`nix/features/resolver.nix`), and it's the only resolver, so a forged answer can't skip DANE.

## SSH

sshd (`nix/features/ssh.nix`) only accepts the hybrid post-quantum key exchanges `mlkem768x25519-sha256` and `sntrup761x25519-sha512`, and only the ciphers `aes256-gcm@openssh.com` and `chacha20-poly1305@openssh.com`. Host keys and login keys must be `ssh-mldsa44-ed25519`, and the hosts pin kleiner's (`nix/keys/kleiner-host.pub`). The Ed25519 key in `terraform/keys.tf` only installs new servers: NixOS doesn't authorize it.

## Traffic between hosts

Traffic between the servers, and to kleiner at home (media services and backups), goes through a WireGuard mesh (`nix/features/mesh.nix`). Each pair of hosts also shares a pre-shared key from sops, so a quantum computer that breaks WireGuard's X25519 still can't decrypt it. On the mesh, the firewall only opens the ports of services another host uses, to the servers and to the peers the service lists in `clients`.

## Certificates

Every Let's Encrypt certificate uses a P-384 key (`security.acme.defaults.keyType` in `nix/hosts/base/default.nix`), and Let's Encrypt signs its chain with SHA-384. Let's Encrypt doesn't issue post-quantum certificates yet.

## Mail signing

rspamd signs mail from `cpluspatch.com` with an RSA 3072 DKIM key (`nix/services/mail.nix`), published in `terraform/dns.tf`. DKIM has no post-quantum algorithm, and Ed25519 keys aren't widely verified.

## Single sign-on

Keycloak (`nix/services/keycloak.nix`) signs the `default` realm's tokens with ES384, on a P-384 key, and its internal AES key is 256-bit. Clients that ask for RS256 get tokens signed with an RSA 2048 key (`fallback-RS256`), which Keycloak generated for them. The realm keys live in Keycloak's database, not this repository. The OpenID Connect clients here don't support post-quantum signatures yet.

## Secrets

The sops files in `secrets/` are encrypted only to post-quantum age keys (`age1pq`, ML-KEM-768 with X25519), one per host plus an admin key. See [Secrets](secrets.md).

## Data at rest

| What                    | Algorithm                                  |
| ----------------------- | ------------------------------------------ |
| Backups (restic)        | AES-256, see [Backups](backups.md)         |
| PostgreSQL backups      | AES-256 (pgBackRest)                       |
| Local account passwords | yescrypt                                   |
| Mail account passwords  | bcrypt                                     |
