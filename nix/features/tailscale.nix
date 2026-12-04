{config, ...}: {
  services.tailscale = {
    enable = true;
    # MagicDNS would otherwise point resolv.conf at Tailscale's resolver, bypassing Unbound
    extraSetFlags = ["--accept-dns=false"];
  };

  # MagicDNS names, through Tailscale's resolver. ts.net is unsigned, so Unbound accepts them
  services.unbound.settings.forward-zone = [
    {
      name = "ts.net.";
      forward-addr = ["100.100.100.100" "fd7a:115c:a1e0::53"];
    }
  ];

  networking.firewall.trustedInterfaces = [config.services.tailscale.interfaceName];
}
