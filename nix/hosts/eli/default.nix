{
  imports = [
    ../../services/garage.nix
    ../../services/minecraft-servers
  ];

  # ZFS' cache can grow to most of the RAM by default, leaving the 5 GiB Minecraft heap
  # little room. 1 GiB is plenty for a single game world
  boot.extraModprobeConfig = "options zfs zfs_arc_max=${toString (1024 * 1024 * 1024)}";

  # Garage compresses and caches its blocks itself, so ZFS only caches metadata, leaving RAM
  # to Minecraft. The quota keeps a runaway bucket from filling the shared pool
  disko.devices.zpool.zroot.datasets.garage = {
    type = "zfs_fs";
    options = {
      mountpoint = "legacy";
      compression = "off";
      primarycache = "metadata";
      quota = "40G";
      "com.sun:auto-snapshot" = "false";
    };
    mountpoint = "/var/lib/garage";
  };

  networking = {
    # Generate with:
    # head -c4 /dev/urandom | od -A none -t x4
    hostId = "3e9e1221";

    # Players connect through HAProxy on faithplate, over the mesh
    firewall.allowedUDPPorts = [
      24454 # Minecraft Simple Voice Chat
    ];
  };
}
