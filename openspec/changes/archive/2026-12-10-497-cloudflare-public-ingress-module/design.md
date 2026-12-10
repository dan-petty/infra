# Design

## Decisions

1. Declare `cloudflare/cloudflare >= 5.0.0` in the module and pin exact `5.30.0` in `tf/examples/cloudflare/versions.tf` per `tf/modules/README.md`.
2. Enforce exact non-wildcard hostnames, a mandatory `http_status:404` catch-all rule, origin TLS verification (`no_tls_verify = false`), exact-path Bypass for webhooks, and Access Service Tokens with `service_auth_401_redirect = true` for remote OTLP telemetry.
3. Cover all three exposure tiers and negative validation cases offline with `mock_provider "cloudflare" {}` in `cloudflare-public-ingress.tftest.hcl`.

## Rejected alternatives

- **Manage public Cloudflare ingress through imperative CLI sync or dashboard edits**: rejected, because devops-cli ADR 0064 requires version-controlled OpenTofu code with plan review.
