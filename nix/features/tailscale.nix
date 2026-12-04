# For admin access only: tailscale0 isn't trusted, so it opens nothing that isn't public.
# Services reach kleiner over the WireGuard mesh
{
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
}
