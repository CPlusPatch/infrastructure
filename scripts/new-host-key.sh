#!/usr/bin/env bash
# Generates the age key a new host decrypts its secrets with, before installing it.
# See "Setting up a new host" in DOCS.md.
set -euo pipefail

dir=$(mktemp -d)
mkdir -p "$dir/var/lib/sops-nix"
chmod 755 "$dir/var" "$dir/var/lib"
chmod 700 "$dir/var/lib/sops-nix"
# Prints the public key, which goes in .sops.yaml
(umask 077 && age-keygen -pq -o "$dir/var/lib/sops-nix/key.txt")

echo "extra files for nixos-anywhere: $dir"
