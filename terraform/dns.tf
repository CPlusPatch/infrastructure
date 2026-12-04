locals {
  # Mail server, and target of the Minecraft SRV record
  mail_host = "${hcloud_server.servers["faithplate"].name}.infra.cpluspatch.com"
}

# Minecraft records
resource "cloudflare_dns_record" "cpluscraft_srv" {
  zone_id  = var.cpluspatch-com-zone_id
  comment  = "SRV record for cpluscraft"
  name     = "_minecraft._tcp.mc.cpluspatch.com"
  type     = "SRV"
  priority = 5
  # Cloudflare derives the service and protocol from the name, and stores the target without
  # a trailing dot. Writing them otherwise makes every plan try to change the record back
  data = {
    priority = 5
    weight   = 0
    port     = 25565
    target   = local.mail_host
  }
  ttl = 1
}

# Email records
resource "cloudflare_dns_record" "email_mx" {
  zone_id  = var.cpluspatch-com-zone_id
  comment  = "MX record for cpluspatch.com"
  name     = "cpluspatch.com"
  type     = "MX"
  priority = 10
  content  = local.mail_host
  ttl      = 1
}

resource "cloudflare_dns_record" "email_spf" {
  zone_id = var.cpluspatch-com-zone_id
  comment = "SPF record for cpluspatch.com"
  name    = "cpluspatch.com"
  type    = "TXT"
  content = "\"v=spf1 a:${local.mail_host} -all\""
  ttl     = 10800
}

resource "cloudflare_dns_record" "email_dmarc" {
  zone_id = var.cpluspatch-com-zone_id
  comment = "DMARC record for cpluspatch.com"
  name    = "_dmarc.cpluspatch.com"
  type    = "TXT"
  content = "\"v=DMARC1; p=reject; rua=mailto:dmarc-reports@cpluspatch.com; ruf=mailto:dmarc-reports@cpluspatch.com; fo=1; ri=86400;\""
  ttl     = 10800
}

# Keyed by selector. TXT strings over 255 characters must be split into several quoted strings
resource "cloudflare_dns_record" "email_dkim" {
  for_each = {
    mail = "\"v=DKIM1; k=rsa; p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQDXwL4re4GT78duA4Nfjo/GZ69GCrH4z0fDZFmQNUpoQvVIst4TNkltLh11XlgpvIKU1mn0dRTiqoMloyhfnlOtawNdjS78B5Pb6XzBjLbWvn8rds84Jt5ruvj1o4XD6ADK4yfc9mpLT1e0pu5gMRhuYrxAGeK1y7+P4N6jfZgFAwIDAQAB\""
    s202612 = join(" ", [
      "\"v=DKIM1; k=rsa; \"",
      "\"p=MIIBojANBgkqhkiG9w0BAQEFAAOCAY8AMIIBigKCAYEA1VuS0hQ38VuK+C0xekjVErIH7FnlhCZrH8vMDtwUxl53SkRYw23/nLBsDFQDpX+7sMsy/yfDG2HHkcwtgIXoTQReMvyQfWCRpTNVXxJHt31pnRoCRnASmoQ9+Ocri+ipbEY8Due1dyelqAOq7BbDt6yAqeij6Q8ztsIBLpPYxND8SuY66lzxvTA04iYGl3U5vI6gJA/kOcHqo2siI\"",
      "\"Vciq4C+QVNeQeOs0spAEVq/cgBBOLEV2yeIAIC6UcUwFIGfOS+oKhcPv4oGP0vl7qy31fvkyfCa3VmxnqRWQvFku6kjUw2PJs91G9qwrEPmyK/pRo1+Hj4fwVi4lc0VU5LHtssI+wsGXroCK3zrppD21g0waEpDWWGcJIiVaJuRY8DP+Xz0Jbl6tXSuHCMR5l8GL2UM29uSeHTykQYYH8uBhagOFutkF/93TYohLcGSsMn3K+dXzupHJF2uol\"",
      "\"ENMslSiWOFOw+9+DuBlnrQ05Nx8WBm1C1lUl4/0Yvm/RQcLe6xAgMBAAE=\"",
    ])
  }

  zone_id = var.cpluspatch-com-zone_id
  comment = "DKIM record for cpluspatch.com"
  name    = "${each.key}._domainkey.cpluspatch.com"
  type    = "TXT"
  content = each.value
  ttl     = 10800
}

moved {
  from = cloudflare_dns_record.email_dkim
  to   = cloudflare_dns_record.email_dkim["mail"]
}

# cpluspatch.dev sends no mail, so receivers should reject anything claiming to come from it
resource "cloudflare_dns_record" "dev_email_spf" {
  zone_id = var.cpluspatch-dev-zone_id
  comment = "SPF record for cpluspatch.dev"
  name    = "cpluspatch.dev"
  type    = "TXT"
  content = "\"v=spf1 -all\""
  ttl     = 10800
}

resource "cloudflare_dns_record" "dev_email_dmarc" {
  zone_id = var.cpluspatch-dev-zone_id
  comment = "DMARC record for cpluspatch.dev"
  name    = "_dmarc.cpluspatch.dev"
  type    = "TXT"
  content = "\"v=DMARC1; p=reject;\""
  ttl     = 10800
}

# Email autodiscover records
resource "cloudflare_dns_record" "email_autodiscover" {
  for_each = {
    submission  = 587
    submissions = 465
    imap        = 143
    imaps       = 993
  }

  zone_id  = var.cpluspatch-com-zone_id
  comment  = "Used for email client autodiscover"
  name     = "_${each.key}._tcp.cpluspatch.com"
  type     = "SRV"
  priority = 5
  # Written as Cloudflare stores them, like the Minecraft record above
  data = {
    priority = 5
    weight   = 0
    port     = each.value
    target   = local.mail_host
  }
  ttl = 3600
}

# Additional records will be CNAMEs to main servers
resource "cloudflare_dns_record" "infra_ipv4" {
  for_each = { for name, server in local.servers : name => server if server.ipv4 }

  zone_id = var.cpluspatch-com-zone_id
  comment = "Main IPv4 record for the ${each.key} server"
  name    = "${each.key}.infra.cpluspatch.com"
  type    = "A"
  content = hcloud_server.servers[each.key].ipv4_address
  ttl     = 1
}

resource "cloudflare_dns_record" "infra_ipv6" {
  for_each = local.servers

  zone_id = var.cpluspatch-com-zone_id
  comment = "Main IPv6 record for the ${each.key} server"
  name    = "${each.key}.infra.cpluspatch.com"
  type    = "AAAA"
  content = hcloud_server.servers[each.key].ipv6_address
  ttl     = 1
}

# Reverse DNS records
resource "hcloud_rdns" "infra_ip_rdns" {
  for_each = { for name, server in local.servers : name => server if server.ipv4 }

  ip_address = hcloud_server.servers[each.key].ipv4_address
  server_id  = hcloud_server.servers[each.key].id
  dns_ptr    = "${each.key}.infra.cpluspatch.com"
}

# Create CNAME records for each server's configured domains
resource "cloudflare_dns_record" "server_cnames" {
  for_each = local.final_domains

  zone_id = each.value.zone
  comment = "CNAME record for ${each.key}"
  name    = each.key
  type    = "CNAME"
  content = "${each.value.name}.infra.cpluspatch.com"
  ttl     = 1
}
