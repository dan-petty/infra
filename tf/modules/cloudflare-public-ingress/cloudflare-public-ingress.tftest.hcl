# Offline unit tests for tf/modules/cloudflare-public-ingress.
# Run with `tofu test` in this directory (no Cloudflare token or network required).
mock_provider "cloudflare" {}

variables {
  account_id = "0123456789abcdef0123456789abcdef"
  zone_id    = "fedcba9876543210fedcba9876543210"
  routes = {
    github_webhook = {
      hostname        = "hooks.example.com"
      path            = "^/webhooks/github$"
      tier            = "webhook_bypass"
      access_app_name = "GitHub Webhooks"
      access_path     = "/webhooks/github"
    }
    otlp_ingest = {
      hostname            = "otlp.example.com"
      path                = "^/v1/(traces|metrics|logs)$"
      tier                = "service_token"
      access_app_name     = "OTLP Telemetry Ingest"
      service_token_names = ["otlp_remote"]
    }
    public_portal = {
      hostname        = "portal.example.com"
      tier            = "access_allow"
      access_app_name = "Public Portal"
      allowed_emails  = ["operator@example.com"]
    }
    public_status = {
      hostname = "status.example.com"
      tier     = "public_waf"
    }
  }
  service_tokens = {
    otlp_remote = {
      name = "otlp-remote-ingest"
    }
  }
  waf_custom_rules = [
    {
      description = "Block non-POST or unsigned requests to hooks.example.com"
      expression  = "(http.host eq \"hooks.example.com\") and not (http.request.method eq \"POST\" and http.request.uri.path eq \"/webhooks/github\")"
    }
  ]
  rate_limit_rules = [
    {
      description         = "Cap webhook edge requests per IP"
      expression          = "(http.host eq \"hooks.example.com\")"
      requests_per_period = 60
      period              = 60
      mitigation_timeout  = 60
    }
  ]
}

run "creates_tunnel_catchall_dns_access_and_rulesets" {
  command = plan

  assert {
    condition     = cloudflare_zero_trust_tunnel_cloudflared.this.config_src == "cloudflare"
    error_message = "The public tunnel must use remote Cloudflare configuration."
  }

  assert {
    condition     = length(cloudflare_zero_trust_tunnel_cloudflared_config.this.config.ingress) == 5
    error_message = "Tunnel config must hold all four routes plus the final 404 catch-all."
  }

  assert {
    condition     = cloudflare_zero_trust_tunnel_cloudflared_config.this.config.ingress[4].service == "http_status:404"
    error_message = "The final tunnel ingress rule must be http_status:404."
  }

  assert {
    condition     = !cloudflare_zero_trust_tunnel_cloudflared_config.this.config.origin_request.no_tls_verify
    error_message = "Origin TLS verification must stay enabled by default."
  }

  assert {
    condition     = length(cloudflare_dns_record.this) == 4 && alltrue([for _, r in cloudflare_dns_record.this : r.proxied && r.type == "CNAME"])
    error_message = "Every distinct public hostname must get a proxied CNAME record."
  }

  assert {
    condition     = cloudflare_zero_trust_access_application.this["github_webhook"].domain == "hooks.example.com/webhooks/github"
    error_message = "Webhook bypass application must scope to the exact webhook path."
  }

  assert {
    condition     = cloudflare_zero_trust_access_policy.webhook_bypass["github_webhook"].decision == "bypass"
    error_message = "Webhook bypass policy must use decision bypass."
  }

  assert {
    condition     = cloudflare_zero_trust_access_policy.service_token["otlp_ingest"].decision == "non_identity" && cloudflare_zero_trust_access_application.this["otlp_ingest"].service_auth_401_redirect
    error_message = "OTLP telemetry route must use a non_identity Service Token policy with 401 redirect enabled."
  }

  assert {
    condition     = cloudflare_zero_trust_access_policy.access_allow["public_portal"].decision == "allow"
    error_message = "Authenticated human route must use decision allow."
  }

  assert {
    condition     = !contains(keys(cloudflare_zero_trust_access_application.this), "public_status")
    error_message = "A public_waf route must not create a Cloudflare Access application."
  }

  assert {
    condition     = length(cloudflare_ruleset.waf_custom) == 1 && cloudflare_ruleset.waf_custom[0].phase == "http_request_firewall_custom"
    error_message = "WAF custom rules must create a zone http_request_firewall_custom ruleset."
  }

  assert {
    condition     = length(cloudflare_ruleset.rate_limit) == 1 && cloudflare_ruleset.rate_limit[0].phase == "http_ratelimit"
    error_message = "Rate limit rules must create a zone http_ratelimit ruleset."
  }
}

run "rejects_wildcard_hostname" {
  command = plan

  variables {
    routes = {
      bad = {
        hostname = "*.example.com"
        tier     = "public_waf"
      }
    }
  }

  expect_failures = [var.routes]
}

run "rejects_webhook_bypass_without_exact_path" {
  command = plan

  variables {
    routes = {
      bad_hook = {
        hostname = "hooks.example.com"
        tier     = "webhook_bypass"
      }
    }
  }

  expect_failures = [var.routes]
}

run "rejects_service_token_route_with_unknown_token" {
  command = plan

  variables {
    routes = {
      bad_otlp = {
        hostname            = "otlp.example.com"
        path                = "^/v1/traces$"
        tier                = "service_token"
        service_token_names = ["missing_token"]
      }
    }
    service_tokens = {}
  }

  expect_failures = [var.service_tokens]
}

run "rejects_access_allow_without_emails" {
  command = plan

  variables {
    routes = {
      bad_portal = {
        hostname = "portal.example.com"
        tier     = "access_allow"
      }
    }
  }

  expect_failures = [var.routes]
}

run "rejects_unknown_tier" {
  command = plan

  variables {
    routes = {
      bad_tier = {
        hostname = "app.example.com"
        tier     = "anonymous"
      }
    }
  }

  expect_failures = [var.routes]
}

run "manages_no_dns_record_of_a_host_that_opts_out" {
  command = plan

  variables {
    routes = {
      github_webhook = {
        hostname    = "hooks.example.com"
        path        = "^/webhooks/github$"
        tier        = "webhook_bypass"
        access_path = "/webhooks/github"
      }
      site_feed = {
        hostname   = "api.example.org"
        path       = "^/feed\\.json$"
        tier       = "public_waf"
        manage_dns = false
      }
    }
  }

  assert {
    condition     = keys(cloudflare_dns_record.this) == ["hooks.example.com"]
    error_message = "Only a host with manage_dns must get a DNS record."
  }

  assert {
    condition = [
      for rule in cloudflare_zero_trust_tunnel_cloudflared_config.this.config.ingress : [rule.hostname, rule.path]
      if rule.hostname == "api.example.org"
    ] == [["api.example.org", "^/feed\\.json$"]]
    error_message = "A host with manage_dns = false must keep its tunnel rule."
  }

  assert {
    condition     = keys(cloudflare_zero_trust_access_application.this) == ["github_webhook"]
    error_message = "A public_waf route with manage_dns = false must not create a Cloudflare Access application."
  }
}

run "rejects_one_host_with_two_values_of_manage_dns" {
  command = plan

  variables {
    routes = {
      feed = {
        hostname   = "api.example.org"
        path       = "^/feed\\.json$"
        tier       = "public_waf"
        manage_dns = false
      }
      status = {
        hostname = "api.example.org"
        path     = "^/status$"
        tier     = "public_waf"
      }
    }
  }

  expect_failures = [var.routes]
}
