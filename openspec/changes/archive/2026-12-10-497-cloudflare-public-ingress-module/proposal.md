# Proposal: #497

## Why

Cloudflare Tunnel ingress routes, WAF rules, rate limits, and Cloudflare Access policies for public traffic were edited manually in the dashboard with no plan review or drift detection (#497, devops-cli ADR 0064).

## What Changes

Adds reusable OpenTofu module `tf/modules/cloudflare-public-ingress`, example root `tf/examples/cloudflare`, offline `mock_provider` unit test script `tests/test-cloudflare-public-ingress-module.sh`, CI `repository-checks` registration, and README entries. This change fits one pull request.

## Capabilities

### New Capabilities

- `tf-cloudflare-public-ingress`: reusable OpenTofu module for a dedicated public Cloudflare Tunnel, proxied CNAME DNS records, WAF custom rules, edge rate limits, and Cloudflare Access Bypass, Service Token, and Allow policies.

## Impact

- `tf/modules/cloudflare-public-ingress/`, `tf/examples/cloudflare/`, `tests/test-cloudflare-public-ingress-module.sh`, `.github/workflows/ci.yml`, `tf/modules/README.md`, `tf/examples/README.md`.

## Feasibility

Verified locally and in CI with `tofu fmt -check`, `tofu validate`, `tofu test` (6 passed, 0 failed), `tflint --recursive`, `trivy config` (0 findings), `shellcheck`, `actionlint`, `yamllint --strict`, and `gitleaks`.

## Existing Tool Considered

The official `cloudflare/cloudflare` v5 OpenTofu provider covers all tunnel, DNS, WAF, rate-limit, and Access resources with zero custom code.
