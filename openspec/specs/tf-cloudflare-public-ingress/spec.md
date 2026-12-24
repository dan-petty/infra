# tf-cloudflare-public-ingress Specification

## Purpose

Provide a reusable OpenTofu module (`tf/modules/cloudflare-public-ingress`) for a dedicated public Cloudflare Tunnel, proxied CNAME records, WAF custom rules, edge rate limits, and Cloudflare Access policies including Service Tokens.

## Requirements

### Requirement: OpenTofu module enforces hardened public Cloudflare ingress and Access tiers

`tf/modules/cloudflare-public-ingress` MUST reject wildcard hostnames and invalid tier configurations, append an `http_status:404` catch-all tunnel rule, keep `no_tls_verify = false`, and support `webhook_bypass`, `service_token`, `access_allow`, and `public_waf` routes.

#### Scenario: Offline OpenTofu unit tests validate all tiers and guardrails
- **WHEN** `tests/test-cloudflare-public-ingress-module.sh` runs `tofu test` with `mock_provider "cloudflare"`
- **THEN** each positive and negative validation run passes with zero errors.

### Requirement: A public host can opt out of DNS management
The module SHALL write the tunnel rule and no DNS record for a host whose routes set `manage_dns = false`, and SHALL write one proxied `CNAME` record for each other host. It MUST refuse two routes of one host with different values of `manage_dns`.

#### Scenario: A host of a second zone
- **WHEN** `tests/test-cloudflare-public-ingress-module.sh` plans a `public_waf` route with `manage_dns = false` and a route that does not set the field
- **THEN** the plan holds the tunnel rule of each host, a DNS record only for the second host, and no Access application for the first host

#### Scenario: One host with two values
- **WHEN** the same test plans two routes of one host, and only one of them sets `manage_dns = false`
- **THEN** the validation of `routes` fails
