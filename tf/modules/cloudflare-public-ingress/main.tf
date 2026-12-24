locals {
  # The hosts whose DNS record this module writes. The owner of a host with manage_dns = false adds
  # its record by hand, so the API token needs no DNS edit rights on the zone of that host.
  dns_hostnames = toset([for _, route in var.routes : route.hostname if route.manage_dns])

  ordered_route_keys = sort(keys(var.routes))

  tunnel_ingress_rules = concat(
    [
      for key in local.ordered_route_keys : merge(
        {
          hostname = var.routes[key].hostname
          service  = coalesce(var.routes[key].service, var.origin_service)
        },
        var.routes[key].path != null ? { path = var.routes[key].path } : {}
      )
    ],
    [
      {
        service = "http_status:404"
      }
    ]
  )

  origin_request_config = merge(
    {
      no_tls_verify = false
    },
    var.origin_ca_pool != null ? { ca_pool = var.origin_ca_pool } : {},
    var.origin_server_name != null ? { origin_server_name = var.origin_server_name } : {}
  )

  access_routes = {
    for key, route in var.routes : key => route
    if route.tier != "public_waf"
  }

  webhook_bypass_routes = {
    for key, route in var.routes : key => route
    if route.tier == "webhook_bypass"
  }

  service_token_routes = {
    for key, route in var.routes : key => route
    if route.tier == "service_token"
  }

  access_allow_routes = {
    for key, route in var.routes : key => route
    if route.tier == "access_allow"
  }

  policy_id_by_route = merge(
    { for key, policy in cloudflare_zero_trust_access_policy.webhook_bypass : key => policy.id },
    { for key, policy in cloudflare_zero_trust_access_policy.service_token : key => policy.id },
    { for key, policy in cloudflare_zero_trust_access_policy.access_allow : key => policy.id },
  )
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "this" {
  account_id = var.account_id
  name       = var.tunnel_name
  config_src = "cloudflare"
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "this" {
  account_id = var.account_id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.this.id

  config = {
    ingress        = local.tunnel_ingress_rules
    origin_request = local.origin_request_config
  }
}

resource "cloudflare_dns_record" "this" {
  for_each = local.dns_hostnames

  zone_id = var.zone_id
  name    = each.value
  type    = "CNAME"
  content = "${cloudflare_zero_trust_tunnel_cloudflared.this.id}.cfargotunnel.com"
  ttl     = 1
  proxied = true
  comment = "Managed by OpenTofu module cloudflare-public-ingress"
}

resource "cloudflare_zero_trust_access_service_token" "this" {
  for_each = var.service_tokens

  account_id = var.account_id
  name       = each.value.name
  duration   = each.value.duration
}

# Tier A: exact-path Bypass policy for signed webhooks (no static IP allowlist; origin verifies HMAC).
resource "cloudflare_zero_trust_access_policy" "webhook_bypass" {
  for_each = local.webhook_bypass_routes

  account_id = var.account_id
  name       = "${coalesce(each.value.access_app_name, each.key)}-bypass"
  decision   = "bypass"
  include    = [{ everyone = {} }]
}

# Tier B: Cloudflare Access Service Token policy for remote OTLP telemetry and machine APIs.
resource "cloudflare_zero_trust_access_policy" "service_token" {
  for_each = local.service_token_routes

  account_id = var.account_id
  name       = "${coalesce(each.value.access_app_name, each.key)}-service-token"
  decision   = "non_identity"
  include = [
    for token_key in each.value.service_token_names : {
      service_token = {
        token_id = cloudflare_zero_trust_access_service_token.this[token_key].id
      }
    }
  ]
}

# Tier C: Cloudflare Access Allow policy for authenticated human-facing public services.
resource "cloudflare_zero_trust_access_policy" "access_allow" {
  for_each = local.access_allow_routes

  account_id       = var.account_id
  name             = "${coalesce(each.value.access_app_name, each.key)}-allow"
  decision         = "allow"
  session_duration = each.value.session_duration
  include = [
    for email in each.value.allowed_emails : {
      email = {
        email = email
      }
    }
  ]
}

resource "cloudflare_zero_trust_access_application" "this" {
  for_each = local.access_routes

  account_id                 = var.account_id
  name                       = coalesce(each.value.access_app_name, each.key)
  domain                     = each.value.access_path != null ? "${each.value.hostname}${each.value.access_path}" : each.value.hostname
  type                       = "self_hosted"
  session_duration           = each.value.session_duration
  service_auth_401_redirect  = each.value.tier == "service_token"
  http_only_cookie_attribute = true
  same_site_cookie_attribute = "lax"
  policies = [
    {
      id         = local.policy_id_by_route[each.key]
      precedence = 1
    }
  ]
}

resource "cloudflare_ruleset" "waf_custom" {
  count = length(var.waf_custom_rules) > 0 ? 1 : 0

  zone_id     = var.zone_id
  name        = "${var.tunnel_name}-waf-custom"
  description = "Custom WAF rules guarding the dedicated public Cloudflare Tunnel."
  kind        = "zone"
  phase       = "http_request_firewall_custom"

  rules = [
    for rule in var.waf_custom_rules : {
      action      = rule.action
      description = rule.description
      enabled     = rule.enabled
      expression  = rule.expression
    }
  ]
}

resource "cloudflare_ruleset" "rate_limit" {
  count = length(var.rate_limit_rules) > 0 ? 1 : 0

  zone_id     = var.zone_id
  name        = "${var.tunnel_name}-rate-limit"
  description = "Edge rate-limiting rules guarding the dedicated public Cloudflare Tunnel."
  kind        = "zone"
  phase       = "http_ratelimit"

  rules = [
    for rule in var.rate_limit_rules : {
      action      = rule.action
      description = rule.description
      enabled     = rule.enabled
      expression  = rule.expression
      ratelimit = {
        characteristics     = rule.characteristics
        period              = rule.period
        requests_per_period = rule.requests_per_period
        mitigation_timeout  = rule.mitigation_timeout
      }
    }
  ]
}
