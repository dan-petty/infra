# cloudflare-public-ingress

Reusable OpenTofu module for a dedicated, hardened public Cloudflare ingress plane (devops-cli ADR 0064).

## What It Creates

- One dedicated `cloudflare_zero_trust_tunnel_cloudflared` and remote `cloudflare_zero_trust_tunnel_cloudflared_config` with exact `hostname`/`path` routes, origin TLS verification (`no_tls_verify = false`), and a mandatory `http_status:404` catch-all rule.
- Proxied `CNAME` DNS records (`cloudflare_dns_record`) for each distinct public hostname.
- Cloudflare Access applications, policies, and Service Tokens across three exposure tiers:
  - `webhook_bypass`: exact-path Bypass policy (no static IP allowlist; origin verifies cryptographic signatures).
  - `service_token`: `non_identity` Cloudflare Access Service Token policy with `service_auth_401_redirect = true` for remote OTLP telemetry and machine APIs.
  - `access_allow`: email-based `allow` policy for human-facing authenticated services.
  - `public_waf`: no Access application (protected by Managed WAF and custom rules).
- Optional zone `http_request_firewall_custom` WAF ruleset and `http_ratelimit` ruleset.

## Consumers

- `dan-petty/homelab` (`tf/cloudflare/`, `dan-petty/homelab#1224`) at a release tag.
- Example root: [`tf/examples/cloudflare`](../../examples/cloudflare).
