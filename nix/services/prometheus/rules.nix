# Prometheus' alert rules. The table in docs/monitoring.md lists them
let
  # Available memory including ZFS' cache above its minimum, which ZFS frees under pressure
  # but the kernel doesn't count in MemAvailable
  memAvailable = "(node_memory_MemAvailable_bytes + clamp_min(node_zfs_arc_size - node_zfs_arc_c_min, 0))";

  # Excludes pseudo and network filesystems that come and go
  realFs = ''fstype!~"tmpfs|ramfs|squashfs|overlay|autofs|cifs|fuse.*",mountpoint!~"/run.*|/var/lib/docker.*|/nix/store|/[.]zfs/.*"'';
in [
  {
    name = "hosts";
    rules = [
      {
        alert = "HostDown";
        expr = ''up{job="node"} == 0'';
        for = "3m";
        labels.severity = "critical";
        annotations.summary = "{{ $labels.instance }} is unreachable";
        annotations.description = "Prometheus can't scrape its node exporter";
      }
      {
        alert = "ScrapeTargetDown";
        expr = ''up{job!="node"} == 0'';
        for = "10m";
        labels.severity = "warning";
        annotations.summary = "{{ $labels.job }} metrics unavailable ({{ $labels.instance }})";
      }
      {
        alert = "DiskSpaceLow";
        expr = "node_filesystem_avail_bytes{${realFs}} / node_filesystem_size_bytes < 0.15";
        for = "10m";
        labels.severity = "warning";
        annotations.summary = "{{ $labels.instance }}: {{ $labels.mountpoint }} is almost full";
        annotations.description = "{{ $value | humanizePercentage }} free";
      }
      {
        alert = "DiskSpaceCritical";
        expr = "node_filesystem_avail_bytes{${realFs}} / node_filesystem_size_bytes < 0.05";
        for = "5m";
        labels.severity = "critical";
        annotations.summary = "{{ $labels.instance }}: {{ $labels.mountpoint }} is full";
        annotations.description = "{{ $value | humanizePercentage }} free";
      }
      {
        alert = "DiskFillsWithin24h";
        expr = "predict_linear(node_filesystem_avail_bytes{${realFs}}[6h], 86400) < 0 and node_filesystem_avail_bytes / node_filesystem_size_bytes < 0.3";
        for = "1h";
        labels.severity = "warning";
        annotations.summary = "{{ $labels.instance }}: {{ $labels.mountpoint }} will be full within a day at its current rate";
      }
      {
        # Processes are spending time waiting for memory (pressure stall information).
        # Low available memory or full swap alone are normal, e.g. with Minecraft's fixed heap
        alert = "MemoryPressure";
        expr = "rate(node_pressure_memory_waiting_seconds_total[5m]) > 0.1";
        for = "15m";
        labels.severity = "warning";
        annotations.summary = "{{ $labels.instance }} is short on memory";
        annotations.description = "Processes spent {{ $value | humanizePercentage }} of their time waiting for memory";
      }
      {
        alert = "MemoryAlmostExhausted";
        expr = "${memAvailable} / node_memory_MemTotal_bytes < 0.02";
        for = "5m";
        labels.severity = "critical";
        annotations.summary = "{{ $labels.instance }} is about to run out of memory";
        annotations.description = "{{ $value | humanizePercentage }} available";
      }
      {
        alert = "HighCpu";
        expr = ''1 - avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) > 0.9'';
        for = "30m";
        labels.severity = "warning";
        annotations.summary = "{{ $labels.instance }} CPU busy for 30 minutes";
        annotations.description = "{{ $value | humanizePercentage }} used";
      }
      {
        alert = "ZfsPoolUnhealthy";
        expr = ''node_zfs_zpool_state{state!="online"} == 1'';
        labels.severity = "critical";
        annotations.summary = "{{ $labels.instance }}: ZFS pool {{ $labels.zpool }} is {{ $labels.state }}";
      }
    ];
  }
  {
    name = "services";
    rules = [
      {
        alert = "UnitFailed";
        expr = ''node_systemd_unit_state{state="failed"} == 1'';
        for = "1m";
        labels.severity = "warning";
        annotations.summary = "{{ $labels.name }} failed on {{ $labels.instance }}";
        annotations.description = "journalctl -u {{ $labels.name }}";
      }
      {
        alert = "BackupStale";
        # Timers that never ran report 0. Full PostgreSQL backups are weekly, the rest daily
        expr = ''
          (time() - node_systemd_timer_last_trigger_seconds{name=~"(restic-backups-|pgbackrest-main-incr|postgresqlBackup).*"} > 36 * 3600
            or time() - node_systemd_timer_last_trigger_seconds{name=~"pgbackrest-main-full.*"} > 8 * 86400)
          and node_systemd_timer_last_trigger_seconds > 0
        '';
        labels.severity = "warning";
        annotations.summary = "{{ $labels.name }} hasn't run for {{ $value | humanizeDuration }} on {{ $labels.instance }}";
      }
      {
        alert = "RedisDown";
        expr = "redis_up == 0";
        for = "2m";
        labels.severity = "critical";
        annotations.summary = "Redis {{ $labels.instance }} is down";
      }
      {
        # No maxmemory: Sharkey's job queues live in Redis and eviction would drop jobs
        alert = "RedisMemoryHigh";
        expr = ''redis_memory_used_bytes / on() group_left() node_memory_MemTotal_bytes{instance="freeman"} > 0.1'';
        for = "15m";
        labels.severity = "warning";
        annotations.summary = "Redis {{ $labels.instance }} uses {{ $value | humanizePercentage }} of freeman's memory";
      }
      {
        # archive_timeout archives a segment at least every 5 minutes, so this usually means
        # a pgbackrest repo is unreachable
        alert = "WalArchivingStalled";
        expr = "pg_stat_archiver_last_archive_age > 1800";
        labels.severity = "warning";
        annotations.summary = "PostgreSQL hasn't archived WAL for {{ $value | humanizeDuration }} on {{ $labels.instance }}";
        annotations.description = "journalctl -u postgresql | grep -A1 'archive-push command encountered'";
      }
      {
        alert = "PostgresDown";
        expr = "pg_up == 0";
        for = "2m";
        labels.severity = "critical";
        annotations.summary = "PostgreSQL is down on {{ $labels.instance }}";
      }
      {
        alert = "PostgresConnectionsHigh";
        expr = "sum by (instance) (pg_stat_activity_count) / on(instance) pg_settings_max_connections > 0.8";
        for = "10m";
        labels.severity = "warning";
        annotations.summary = "PostgreSQL on {{ $labels.instance }} uses {{ $value | humanizePercentage }} of max_connections";
      }
    ];
  }
  {
    name = "endpoints";
    rules = [
      {
        alert = "EndpointDown";
        expr = ''probe_success{job!="blackbox-mesh"} == 0'';
        for = "5m";
        labels.severity = "critical";
        annotations.summary = "{{ $labels.instance }} is down";
        annotations.description = "Probed from freeman";
      }
      {
        # WireGuard can still handshake when the peer has lost its mesh address
        alert = "MeshPeerDown";
        expr = ''probe_success{job="blackbox-mesh"} == 0'';
        for = "5m";
        # kleiner is sometimes off on purpose
        labels.severity = "warning";
        annotations.summary = "{{ $labels.instance }} is unreachable over the mesh";
        annotations.description = "Check its address: ip -6 addr show wg-mesh";
      }
      {
        alert = "CertificateExpiringSoon";
        expr = "(probe_ssl_earliest_cert_expiry - time()) / 86400 < 14";
        for = "1h";
        labels.severity = "warning";
        annotations.summary = "Certificate for {{ $labels.instance }} expires in {{ $value | humanize }} days";
        annotations.description = "ACME renews certificates 30 days before expiry, so renewal is failing";
      }
    ];
  }
]
