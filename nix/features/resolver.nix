{lib, ...}: {
  services.resolved.enable = false;
  services.unbound.enable = true;

  # Local only: glibc retries the next server on SERVFAIL, so a failed validation would fall
  # back to an unvalidated answer
  networking.nameservers = lib.mkForce ["127.0.0.1" "::1"];
}
