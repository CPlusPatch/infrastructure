# Bans scrapers and vulnerability scanners listed in banlist-data.nix: their addresses at the
# firewall, their paths, user agents and headers in HAProxy
{
  lib,
  pkgs,
  ...
}: let
  banlist = import ./banlist-data.nix;

  isIpv6 = lib.hasInfix ":";
  ipv4 = lib.filter (ip: !isIpv6 ip) banlist.ips;
  ipv6 = lib.filter isIpv6 banlist.ips;

  # Only web traffic is dropped: mail, Minecraft and SSH stay reachable, since the list also
  # covers cloud providers that legitimate mail servers send from
  ruleset = pkgs.writeText "banlist.nft" ''
    # Replaced in one transaction: creating the table first makes the delete always succeed
    table inet banlist
    delete table inet banlist

    table inet banlist {
      # auto-merge, as some ranges overlap
      set ipv4 {
        type ipv4_addr
        flags interval
        auto-merge
        elements = { ${lib.concatStringsSep ", " ipv4} }
      }

      set ipv6 {
        type ipv6_addr
        flags interval
        auto-merge
        elements = { ${lib.concatStringsSep ", " ipv6} }
      }

      # Exported to Prometheus by banlist-metrics
      counter dropped_ipv4 {}
      counter dropped_ipv6 {}

      # Before the NixOS firewall (iptables, at priority 0)
      chain input {
        type filter hook input priority -10; policy accept;
        iifname "enp1s0" ip saddr @ipv4 meta l4proto { tcp, udp } th dport { 80, 443 } counter name dropped_ipv4 drop
        iifname "enp1s0" ip6 saddr @ipv6 meta l4proto { tcp, udp } th dport { 80, 443 } counter name dropped_ipv6 drop
      }
    }
  '';

  nft = "${pkgs.nftables}/bin/nft";

  # Paths are shell-style globs, where * matches anything
  globToRegex = glob: "^" + lib.concatMapStringsSep ".*" lib.escapeRegex (lib.splitString "*" glob) + "$";
  # HAProxy's -i flag replaces the inline (?i)
  caseInsensitive = lib.removePrefix "(?i)";
  patterns = name: lines: pkgs.writeText "banlist-${name}" (lib.concatLines lines);

  # Banned crawlers asking for robots.txt are told to stay away, which the honest ones respect.
  # Everyone else gets the service's own robots.txt
  robotsTxt = pkgs.writeText "banlist-robots.txt" ''
    User-agent: *
    Disallow: /
  '';

  bannedHeader = "banned_header" + lib.optionalString (banlist.headers.exclude != []) " !allowed_header";

  # Closes the connection without an answer, unlogged
  dropBackend = name: ''
    backend ${name}
      http-request set-log-level silent
      http-request silent-drop
  '';

  textfileDir = "/var/lib/prometheus-node-exporter-text";

  headerAcl = acl: header:
    if header.value == "*"
    then "acl ${acl} req.hdr(${header.name}) -m found"
    else "acl ${acl} req.hdr(${header.name}) -i ${header.value}";
in {
  # For nft list table inet banlist
  environment.systemPackages = [pkgs.nftables];

  systemd.services.banlist = {
    description = "Drop web traffic from banned addresses";
    wantedBy = ["multi-user.target"];
    before = ["network-pre.target"];
    wants = ["network-pre.target"];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${nft} -f ${ruleset}";
      ExecStop = "${nft} delete table inet banlist";
    };
  };

  # Checks the ruleset at build time, like the NixOS nftables module, in a userspace kernel
  system.checks = [
    (pkgs.runCommand "check-banlist-ruleset" {} ''
      LD_PRELOAD="${pkgs.lklWithFirewall.lib}/lib/liblkl-hijack.so" ${nft} --check --file ${ruleset}
      touch $out
    '')
  ];

  # Routed ahead of every vhost, so they never reach a service, and without telling them they're
  # blocked, which would only make them come back disguised: scanners get an empty 404, as if
  # there was nothing there, and crawlers a closed connection, like a network error. The drops
  # aren't logged, they would fill the log. Each list is a file, as HAProxy's configuration
  # lines have a length limit
  modules.haproxy.earlyAcls.banlist = ''
    acl banned_path path -m reg -f ${patterns "paths" (map globToRegex banlist.paths)}
    acl banned_agent hdr(User-Agent) -m reg -i -f ${patterns "user-agents" [(caseInsensitive banlist.userAgents)]}
    ${lib.concatMapStringsSep "\n" (headerAcl "banned_header") banlist.headers.include}
    ${lib.concatMapStringsSep "\n" (headerAcl "allowed_header") banlist.headers.exclude}
    # Google's own crawlers, from Google's addresses
    acl googlebot_agent hdr(User-Agent) -m reg -i -f ${patterns "googlebot-agents" [(caseInsensitive banlist.googlebot.userAgents)]}
    acl googlebot_ip src -f ${patterns "googlebot-ips" banlist.googlebot.ips}

    acl robots_txt path /robots.txt

    use_backend banlist-robots if robots_txt banned_agent || robots_txt googlebot_agent googlebot_ip
    use_backend banlist-paths if banned_path
    use_backend banlist-agents if banned_agent
    use_backend banlist-googlebot if googlebot_agent googlebot_ip
    ${lib.optionalString (banlist.headers.include != []) "use_backend banlist-headers if ${bannedHeader}"}
  '';

  # One backend per kind of ban, so HAProxy's metrics count them apart
  modules.haproxy.backends = {
    banlist-robots = ''
      backend banlist-robots
        http-request return status 200 content-type text/plain file ${robotsTxt}
    '';
    banlist-paths = ''
      backend banlist-paths
        http-request return status 404
    '';
    banlist-agents = dropBackend "banlist-agents";
    banlist-googlebot = dropBackend "banlist-googlebot";
    banlist-headers = lib.mkIf (banlist.headers.include != []) (dropBackend "banlist-headers");
  };

  # The firewall's drop counters, for node_exporter's textfile collector
  services.prometheus.exporters.node.extraFlags = ["--collector.textfile.directory=${textfileDir}"];
  systemd.tmpfiles.rules = ["d ${textfileDir} 0755 root root -"];

  systemd.services.banlist-metrics = {
    description = "Export the banlist's drop counters to node_exporter";
    wantedBy = ["multi-user.target"];
    after = ["banlist.service"];
    path = [pkgs.nftables pkgs.jq pkgs.coreutils];
    # A loop instead of a timer, which would log every run
    script = ''
      while true; do
        nft -j list counters table inet banlist | jq -r '
          [.nftables[].counter | select(.) | {family: (.name | ltrimstr("dropped_")), packets, bytes}] as $c
          | "# TYPE banlist_dropped_packets_total counter",
            ($c[] | "banlist_dropped_packets_total{family=\"\(.family)\"} \(.packets)"),
            "# TYPE banlist_dropped_bytes_total counter",
            ($c[] | "banlist_dropped_bytes_total{family=\"\(.family)\"} \(.bytes)")
        ' > ${textfileDir}/banlist.prom.tmp
        mv ${textfileDir}/banlist.prom.tmp ${textfileDir}/banlist.prom
        sleep 15
      done
    '';
    serviceConfig.Restart = "always";
  };
}
