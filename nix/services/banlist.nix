# Bans scrapers and vulnerability scanners: their addresses at the firewall, their paths, user
# agents and headers in HAProxy. The data lives in banlist/ and is rendered by the banlist tool
{
  lib,
  pkgs,
  ...
}: let
  data = ./banlist;
  rules = (builtins.fromTOML (builtins.readFile ./banlist/rules.toml)).rule;

  # The nftables table and HAProxy's pattern files
  rendered = pkgs.runCommand "banlist-rendered" {nativeBuildInputs = [pkgs.banlist];} ''
    banlist render nftables ${data} --out $out --interface enp1s0
    banlist render haproxy-nix ${data} --out $out
  '';

  nft = "${pkgs.nftables}/bin/nft";

  # Banned crawlers asking for robots.txt are told to stay away, which the honest ones respect.
  # Everyone else gets the service's own robots.txt
  robotsTxt = pkgs.writeText "banlist-robots.txt" ''
    User-agent: *
    Disallow: /
  '';

  # Mirrors the banlist tool's haproxy target. Firewall rules have nothing to do in HAProxy
  haproxyRules = lib.filter (rule: (rule.enabled or true) && (rule.action or (throw "banlist: rule ${rule.name} needs an action")) != "firewall-drop") rules;

  aclId = rule: "banlist_${lib.replaceStrings ["-"] ["_"] rule.name}";

  headerAcl = name: header:
    if header.value == "*"
    then "acl ${name} req.hdr(${header.name}) -m found"
    else "acl ${name} req.hdr(${header.name}) -i ${header.value}";

  # The rule's acl lines and the conditions that select its requests
  ruleAcls = rule: let
    id = aclId rule;
    match = rule.match;
    numbered = prefix: headers:
      lib.imap1 (n: header: {
        name = "${id}_${prefix}_${toString n}";
        inherit header;
      })
      headers;
    headers = numbered "header" (match.headers or []);
    unless = numbered "unless" (rule.unless.headers or []);
    acls =
      lib.optional (match ? paths) {
        name = "${id}_path";
        line = "path -m reg -i -f ${rendered}/${rule.name}.paths";
      }
      ++ lib.optional (match ? agents) {
        name = "${id}_agent";
        line = "req.fhdr(User-Agent) -m sub -i -f ${rendered}/${rule.name}.agents";
      }
      ++ lib.optional (match ? ips) {
        name = "${id}_ip";
        line = "src -f ${rendered}/${rule.name}.ips";
      };
  in {
    lines =
      map (acl: "acl ${acl.name} ${acl.line}") acls
      ++ map (h: headerAcl h.name h.header) (headers ++ unless);
    conditions = map (acl: acl.name) acls ++ map (h: h.name) headers ++ map (h: "!${h.name}") unless;
  };

  parts = map (rule: {inherit rule;} // ruleAcls rule) haproxyRules;
  allowParts = lib.filter (part: part.rule.action == "allow") parts;
  blockParts = lib.filter (part: part.rule.action != "allow") parts;
  robotsParts = lib.filter (part: part.rule.robots or false) blockParts;

  # Allow rules beat every block rule
  guard = lib.optionalString (allowParts != []) " !{ var(txn.banlist_allow) -m bool }";
  when = part: "${lib.concatStringsSep " " part.conditions}${guard}";

  # Closes the connection without an answer, unlogged
  dropBackend = name: ''
    backend ${name}
      http-request set-log-level silent
      http-request silent-drop
  '';

  backendFor = rule: let
    name = "banlist-${rule.name}";
  in
    if rule.action == "silent-drop"
    then dropBackend name
    else if rule.action == "not-found"
    then ''
      backend ${name}
        http-request return status 404
    ''
    else throw "banlist: unsupported action ${rule.action} in rule ${rule.name}";

  textfileDir = "/var/lib/prometheus-node-exporter-text";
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
      ExecStart = "${nft} -f ${rendered}/banlist.nft";
      ExecStop = "${nft} delete table inet banlist";
    };
  };

  # Checks the ruleset at build time, like the NixOS nftables module, in a userspace kernel
  system.checks = [
    (pkgs.runCommand "check-banlist-ruleset" {} ''
      LD_PRELOAD="${pkgs.lklWithFirewall.lib}/lib/liblkl-hijack.so" ${nft} --check --file ${rendered}/banlist.nft
      touch $out
    '')
  ];

  # Ahead of every vhost and unlogged, see docs/banlist.md. Each list is a file, as HAProxy's
  # config lines have a length limit
  modules.haproxy.earlyAcls.banlist = lib.concatLines (
    lib.optional (robotsParts != []) "acl banlist_robots_txt path /robots.txt"
    ++ lib.concatMap (part: part.lines) parts
    ++ map (part: "http-request set-var(txn.banlist_allow) bool(true) if ${lib.concatStringsSep " " part.conditions}") allowParts
    ++ map (part: "use_backend banlist-robots if banlist_robots_txt ${when part}") robotsParts
    ++ map (part: "use_backend banlist-${part.rule.name} if ${when part}") blockParts
  );

  # One backend per kind of ban, so HAProxy's metrics count them apart
  modules.haproxy.backends =
    lib.optionalAttrs (robotsParts != []) {
      banlist-robots = ''
        backend banlist-robots
          http-request return status 200 content-type text/plain file ${robotsTxt}
      '';
    }
    // lib.listToAttrs (map (part: lib.nameValuePair "banlist-${part.rule.name}" (backendFor part.rule)) blockParts);

  # The firewall's drop and allow counters, for node_exporter's textfile collector
  services.prometheus.exporters.node.extraFlags = ["--collector.textfile.directory=${textfileDir}"];
  systemd.tmpfiles.rules = ["d ${textfileDir} 0755 root root -"];

  systemd.services.banlist-metrics = {
    description = "Export the banlist's counters to node_exporter";
    wantedBy = ["multi-user.target"];
    after = ["banlist.service"];
    path = [pkgs.nftables pkgs.jq pkgs.coreutils];
    # A loop instead of a timer, which would log every run
    script = ''
      while true; do
        nft -j list counters table inet banlist | jq -r '
          [.nftables[].counter | select(.) | {packets, bytes} + (.name | capture("^(?<kind>dropped|allowed)_(?<rule>.+)_(?<family>ipv[46])$"))] as $c
          | ("dropped", "allowed") as $kind
          | ("packets", "bytes") as $unit
          | "# TYPE banlist_\($kind)_\($unit)_total counter",
            ($c[] | select(.kind == $kind) | "banlist_\($kind)_\($unit)_total{rule=\"\(.rule)\",family=\"\(.family)\"} \(.[$unit])")
        ' > ${textfileDir}/banlist.prom.tmp
        mv ${textfileDir}/banlist.prom.tmp ${textfileDir}/banlist.prom
        sleep 15
      done
    '';
    serviceConfig.Restart = "always";
  };
}
