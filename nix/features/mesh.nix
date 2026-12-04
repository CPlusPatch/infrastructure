# IPv6-only WireGuard mesh for inter-host traffic. Each pair also shares a preshared key,
# which keeps the tunnel secure against a future quantum attack on WireGuard's X25519
{
  config,
  lib,
  pkgs,
  infra,
  ...
}: let
  self = config.networking.hostName;
  port = 51820;
  others = removeAttrs infra.mesh [self];

  secret = name: config.sops.secrets.${name}.path;
  pairSecret = peer: "wireguard/psk/${lib.concatStringsSep "-" (lib.sort lib.lessThan [self peer])}";

  # Peers that aren't servers (kleiner) have no fixed address and dial in instead
  peers = lib.mapAttrsToList (peer: address:
    {
      PublicKey = lib.trim (builtins.readFile ../keys/wireguard-${peer}.pub);
      PresharedKeyFile = secret (pairSecret peer);
      AllowedIPs = ["${address}/128"];
    }
    // lib.optionalAttrs (infra.hosts ? ${peer}) {
      Endpoint = "${infra.hosts.${peer}.network_ipv4}:${toString port}";
    })
  others;
in {
  systemd.network = {
    netdevs."40-wg-mesh" = {
      netdevConfig = {
        Name = "wg-mesh";
        Kind = "wireguard";
      };
      wireguardConfig = {
        ListenPort = port;
        PrivateKeyFile = secret "wireguard/private_key";
      };
      wireguardPeers = peers;
    };

    networks."40-wg-mesh" = {
      matchConfig.Name = "wg-mesh";
      address = ["${infra.mesh.${self}}/64"];
    };
  };

  sops.secrets = lib.genAttrs (["wireguard/private_key"] ++ map pairSecret (lib.attrNames others)) (name: {
    owner = "systemd-network";
    mode = "0400";
    restartUnits = ["systemd-networkd.service"];
  });

  # For `wg show`
  environment.systemPackages = [pkgs.wireguard-tools];

  # The servers peer over the private network, kleiner over the public one
  networking.firewall.interfaces.enp7s0.allowedUDPPorts = [port];
  networking.firewall.interfaces.enp1s0.allowedUDPPorts = [port];

  # For clients that can't take an IPv6 address, like Immich
  networking.hosts = lib.mapAttrs' (name: address: lib.nameValuePair address ["${name}.mesh.internal"]) infra.mesh;

  # Also in DNS, for clients that skip /etc/hosts, like Sharkey's cacheable-lookup
  services.unbound.settings.server = {
    local-zone = [''"mesh.internal." static''];
    local-data = lib.mapAttrsToList (name: address: ''"${name}.mesh.internal. AAAA ${address}"'') infra.mesh;
  };

  # Services bind mesh addresses before wg-mesh has them
  boot.kernel.sysctl."net.ipv6.ip_nonlocal_bind" = 1;
}
