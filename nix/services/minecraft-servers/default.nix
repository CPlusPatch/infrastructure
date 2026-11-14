# Shared setup for the Minecraft servers on eli. Each server has its own file here
{config, ...}: {
  imports = [
    ./wiki.nix
  ];

  # Substituted into server files (@VARNAME@) by nix-minecraft
  sops.templates."minecraft.env" = {
    content = ''
      RCON_PASSWORD=${config.sops.placeholder."minecraft/rcon_password"}
    '';
    owner = config.services.minecraft-servers.user;
  };

  services.minecraft-servers = {
    enable = true;
    eula = true;

    environmentFile = config.sops.templates."minecraft.env".path;

    managementSystem.systemd-socket.enable = true;
  };

  services.backups.jobs.minecraft.source = "/srv/minecraft";
}
