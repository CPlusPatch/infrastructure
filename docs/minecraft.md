# Minecraft

`eli` runs one server, `wiki`, with the Yuri-Aero modpack. Players connect to `mc.cpluspatch.com`, which is HAProxy on `faithplate` forwarding to `eli` over the mesh, so `eli` doesn't expose the game port. The other modpacks in `assets/` are from older servers.

```bash
journalctl -u minecraft-server-<name> -f                   # console output
echo 'neoforge tps' > /run/minecraft/<name>.stdin          # run a console command
systemctl restart minecraft-server-<name>
```

RCON is on port 10003, with the password in `minecraft/rcon_password` in `secrets/eli.yaml`.

## Configuration

Each server has its own file in `nix/services/minecraft-servers/`, imported by `default.nix` there. `default.nix` holds the shared setup: EULA, RCON secret, management socket and backups.

The `wiki` server's JVM settings and `server.properties` are in `wiki.nix`: a 5 GiB heap with G1 and Aikar's flags. Don't go above 5 GiB. The host has 8 GiB, and ZFS' cache is capped at 1 GiB to leave room for it.

A deploy that changes the server's config stops it and only starts its socket. Start it with `systemctl start minecraft-server-wiki`.

## Updating the modpack

1. Replace the `.mrpack` in `assets/`.
2. Update `packHash` in the server's file. The build prints the right hash if it's wrong.
3. Mods that crash on startup can go in `excludedMods`.
