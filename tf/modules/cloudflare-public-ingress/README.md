# cloudflare-public-ingress

Reusable OpenTofu module for a dedicated, hardened public Cloudflare ingress plane (devops-cli ADR 0064).

## What It Creates

- One dedicated `cloudflare_zero_trust_tunnel_cloudflared` and remote `cloudflare_zero_trust_tunnel_cloudflared_config` with exact `hostname`/`path` routes, origin TLS verification (`no_tls_verify = false`), and a mandatory `http_status:404` catch-all rule.
- Proxied `CNAME` DNS records (`cloudflare_dns_record`) for each distinct public hostname, except a hostname with `manage_dns = false` ("A host in a second DNS zone").
- Cloudflare Access applications, policies, and Service Tokens across three exposure tiers:
  - `webhook_bypass`: exact-path Bypass policy (no static IP allowlist; origin verifies cryptographic signatures).
  - `service_token`: `non_identity` Cloudflare Access Service Token policy with `service_auth_401_redirect = true` for remote OTLP telemetry and machine APIs.
  - `access_allow`: email-based `allow` policy for human-facing authenticated services.
  - `public_waf`: no Access application (protected by Managed WAF and custom rules).
- Optional zone `http_request_firewall_custom` WAF ruleset and `http_ratelimit` ruleset.

## A host in a second DNS zone

The module writes DNS records only in the zone `zone_id`. Set `manage_dns = false` on each route of a host in another zone of the same Cloudflare account:

```hcl
routes = {
  site_feed = {
    hostname   = "api.example.org"
    path       = "^/feed\\.json$"
    tier       = "public_waf"
    manage_dns = false
  }
}
```

The module then writes the tunnel rule of the host and no DNS record. The owner of that zone adds one record by hand: a proxied `CNAME` from the host to the output `tunnel_cname`. Thus the API token needs no DNS edit rights on that zone. Cloudflare cannot limit these rights to one record, and the zone can hold the mail records of its domain.

- All routes of one host must have the same value. The default is `true`.
- `manage_dns = false` on a host that has a record from this module deletes that record.
- `waf_custom_rules` and `rate_limit_rules` apply only to the zone `zone_id`. They do not protect a host of another zone. Add the edge rules of that zone in the root module.
- A tunnel serves only DNS records of its own Cloudflare account.
- A root module that declares its own type for `routes` must also declare `manage_dns`. OpenTofu drops a field that the type does not name, with no error, and the module then writes the record.

## Consumers

- `dan-petty/homelab` (`tf/cloudflare/`, `dan-petty/homelab#1224`) at a release tag.
- Example root: [`tf/examples/cloudflare`](../../examples/cloudflare).
