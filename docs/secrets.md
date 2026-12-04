# Secrets

Secrets are [sops](https://github.com/getsops/sops) files in `secrets/`, encrypted with post-quantum age keys (`age1pq`). Each host decrypts with its own key in `/var/lib/sops-nix/key.txt`, and only receives the files it needs:

| File | Readable by |
|------|-------------|
| `common.yaml` | all hosts (backup credentials) |
| `faithplate-freeman.yaml` | `faithplate`, `freeman` (database passwords both sides need, their mesh PSK) |
| `eli-faithplate.yaml`, `eli-freeman.yaml` | the two hosts in the name (their mesh PSK) |
| `faithplate.yaml` | `faithplate` |
| `freeman.yaml` | `freeman` |
| `eli.yaml` | `eli` |

My personal age key (`~/.config/sops/age/keys.txt`) reads all of them. Recipients are set in `.sops.yaml`. Make a new key with `age-keygen -pq`.

```bash
sops secrets/faithplate.yaml                    # open in $EDITOR
sops decrypt --extract '["ntfy"]["topic"]' secrets/freeman.yaml

# Add a value without it ending up in shell history
read -rs V && printf '%s' "$V" | jq -Rs . \
  | sops set --value-stdin secrets/faithplate.yaml '["service"]["password"]'; unset V
```

## Checks

A new secret also goes in `secrets/registry.nix`, under the file it lives in. `nix flake check` compares the registry with the files. sops leaves key names in plaintext, so this works without decrypting anything. It checks that:

- every registered secret exists in its file, and the file holds nothing else
- `.sops.yaml` encrypts each file for exactly the hosts the registry lists, plus admins
- each file is encrypted for those recipients, so `sops updatekeys` was run

## Changing recipients

After changing recipients in `.sops.yaml`, re-encrypt the affected files with `sops updatekeys secrets/<file>.yaml`.

> [!WARNING]
> When removing a recipient, also run `sops rotate -i secrets/<file>.yaml`. `updatekeys` keeps the file's data key, which the removed key can still read from the old ciphertext.
