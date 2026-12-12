# Prints a wg-quick config for a mesh peer that isn't a NixOS server, like kleiner or caroline
{
  lib,
  writeShellApplication,
  jq,
  sops,
  infra,
}: let
  servers =
    lib.mapAttrs (name: host: {
      address = infra.mesh.${name};
      endpoint = "[${host.ipv6}]:${toString infra.meshPort}";
      publicKey = lib.trim (builtins.readFile ../../keys/wireguard-${name}.pub);
    })
    infra.hosts;

  data = builtins.toJSON {
    inherit servers;
    peers = removeAttrs infra.mesh (lib.attrNames infra.hosts);
  };
in
  writeShellApplication {
    name = "mesh-config";
    runtimeInputs = [jq sops];
    text = ''
      data='${data}'
      usage="usage: mesh-config PEER < private.key > wg-mesh.conf"

      peer=''${1:-}
      address=$(jq -r --arg peer "$peer" '.peers[$peer] // empty' <<<"$data")
      if [ -z "$address" ]; then
        echo "$usage" >&2
        echo "PEER must be one of: $(jq -r '.peers | keys | join(", ")' <<<"$data")" >&2
        exit 1
      fi

      if [ -t 0 ]; then
        echo "$usage" >&2
        echo "Pipe the peer's private key to stdin" >&2
        exit 1
      fi
      read -r key || true
      if [ -z "$key" ]; then
        echo "The private key on stdin is empty" >&2
        exit 1
      fi

      if [ ! -d secrets ]; then
        echo "Run from the repo root: secrets/ not found" >&2
        exit 1
      fi

      config="[Interface]
      Address = $address/64
      PrivateKey = $key"

      for server in $(jq -r '.servers | keys[]' <<<"$data"); do
        pair=$(printf '%s\n' "$server" "$peer" | sort | paste -sd-)
        psk=$(sops decrypt --extract "[\"wireguard\"][\"psk\"][\"$pair\"]" "secrets/$server.yaml")
        config+="

      [Peer] # $server
      PublicKey = $(jq -r --arg s "$server" '.servers[$s].publicKey' <<<"$data")
      PresharedKey = $psk
      Endpoint = $(jq -r --arg s "$server" '.servers[$s].endpoint' <<<"$data")
      AllowedIPs = $(jq -r --arg s "$server" '.servers[$s].address' <<<"$data")/128
      PersistentKeepalive = 25"
      done

      printf '%s\n' "$config"
    '';

    meta = {
      description = "Prints a wg-quick config for a mesh peer that isn't a NixOS server";
      mainProgram = "mesh-config";
    };
  }
