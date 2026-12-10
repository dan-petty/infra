# tf-cloudflare-public-ingress Specification

## Purpose

Provide a reusable OpenTofu module (`tf/modules/cloudflare-public-ingress`) for a dedicated public Cloudflare Tunnel, proxied CNAME records, WAF custom rules, edge rate limits, and Cloudflare Access policies including Service Tokens.

## Requirements

### Requirement: OpenTofu module enforces hardened public Cloudflare ingress and Access tiers

`tf/modules/cloudflare-public-ingress` MUST reject wildcard hostnames and invalid tier configurations, append an `http_status:404` catch-all tunnel rule, keep `no_tls_verify = false`, and support `webhook_bypass`, `service_token`, `access_allow`, and `public_waf` routes.

#### Scenario: Offline OpenTofu unit tests validate all tiers and guardrails
- **WHEN** `tests/test-cloudflare-public-ingress-module.sh` runs `tofu test` with `mock_provider "cloudflare"`
- **THEN** all six positive and negative validation runs pass with zero errors.
