# Proposal: #455

## Why

In `tf/github/dan-petty/repositories.yaml`, four entries (`devops-cli`, `devcontainer-features`, `infra`, and `devtools`) list GitHub Actions checks inside `required_checks_any_source`, leaving those checks unbound (`integration_id = null`) so any status source with the same name satisfies the `main` ruleset (#455). Additionally, the `integrations/github` provider cannot manage `code_quality` or `code_coverage` rules (integrations/terraform-provider-github#3664), so `devops tf converge` keeps them in a separate `quality` ruleset that OpenTofu did not monitor for deletion or deactivation.

## What Changes

- Remove `required_checks_any_source` from `devops-cli` (`Static Analysis`, `Tests & Coverage`, `Semantic PR title`), leaving `required_check_integration_id` (`15368`, GitHub Actions) on all three checks.
- Narrow `required_checks_any_source` on `devcontainer-features` to `["CodeQL"]`, on `infra` to `["CodeQL"]`, and on `devtools` to `["CodeQL", "Trivy"]` (app `57789`), binding their GitHub Actions checks to integration `15368`.
- Add `data "github_rest_api" "devops_cli_main_rules"` in `tf/github/dan-petty/main.tf` reading `repos/dan-petty/devops-cli/rules/branches/main?per_page=100` with a `postcondition` requiring both `code_quality` and `code_coverage`, and expose `output "devops_cli_quality_rules"` in `tf/github/dan-petty/outputs.tf`.
- Add `mock_data "github_rest_api"` and `override_data` failure test `missing_code_coverage_rule_fails_the_plan` to `tf/github/dan-petty/tests/repositories.tftest.hcl`.
- Share the open pull request on `tf/github/dan-petty/repositories.yaml` (owner decision of 2026-12-01 forbidding parallel PRs on `repositories.yaml`). `dan-petty/github-workflows#70` remains open, so `#456` is not included.
- This change adds a plan-time branch-rules read and binds live required checks, so it includes a spec delta (`skip_specs: false`). It fits in one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `tf-github-root`: Require `github_rest_api` read and postcondition verification for `devops-cli` `code_quality` and `code_coverage` rules.

## Impact

- Data and root: `tf/github/dan-petty/{repositories.yaml,main.tf,outputs.tf,tests/repositories.tftest.hcl}`.
- Specs: `openspec/specs/tf-github-root/spec.md`.
- Live GitHub after merge: `devops tf converge tf/github/dan-petty` updates the four `main` rulesets to bind GitHub Actions checks to `15368` while keeping `CodeQL` and `Trivy` unbound.

## Feasibility

- Live check-run reads confirmed on 2026-12-08:
  - `devops-cli` (`2f90c776df`): `Static Analysis`, `Tests & Coverage`, `Semantic PR title` report app `15368`.
  - `devcontainer-features` (`621f06e27b`): `Analyze (actions)`, `lint`, `validate` report `15368`; `CodeQL` reports `57789`.
  - `infra` (`d5444cb619`): `Analyze (actions)` reports `15368`; `CodeQL` reports `57789`.
  - `devtools` (`0f508b151b`): `Analyze (actions)`, `Find the release` report `15368`; `CodeQL`, `Trivy` report `57789`.
- `devops gh api "repos/dan-petty/devops-cli/rules/branches/main?per_page=100"` returned `code_quality` and `code_coverage` (`ruleset_id: 28634383`).
- `tests/test-tf-github-root.sh`, `tflint`, `trivy config`, and `tofu validate` all pass offline.

## Existing Tool Considered

OpenTofu v1.13.11 (MPL-2.0) and `integrations/github` v6.13.0 (MIT), already pinned in `tf/github/dan-petty/versions.tf` (verdict `not-applicable` in #455). `required_check_integration_id` binds GitHub Actions checks and `github_rest_api` reads the active branch rules. No custom code is written; no internal code is deleted.
