# Proposal: #448

## Why

The `main` rulesets of `dan-petty/danielpetty.com` (ID `28210754`) and `dan-petty/devtools` (ID `27755504`) do not require `CI gate`, and `danielpetty.com` also disables `code_scanning` and sets `required_checks: []`, allowing pull requests to merge with failed checks (#448). Both repositories already report `CI gate` and `PR title / Semantic PR title` as well as CodeQL results.

## What Changes

- Remove `required_checks: []` and `code_scanning: false` from `danielpetty.com` in `tf/github/dan-petty/repositories.yaml`, so the `github-repository` module defaults (`CI gate`, `PR title / Semantic PR title` bound to integration `15368`, and `CodeQL` with `errors` and `high_or_higher`) apply. Keep `ruleset_allowed_merge_methods`, `ruleset_do_not_enforce_on_create`, and `ruleset_id`.
- Set `devtools` `required_checks` to `["Analyze (actions)", "CI gate", "CodeQL", "PR title / Semantic PR title"]` (removing `Find the release`, `Trivy`, and the two `Build, test and scan` matrix legs covered by `CI gate`) and narrow `required_checks_any_source` to `["CodeQL"]` (consistent with #455, which binds `Analyze (actions)` to GitHub Actions integration `15368`, and removing `Trivy` since it is no longer a required check).
- Share the open pull request on `tf/github/dan-petty/repositories.yaml` (owner decision of 2026-12-01 forbidding parallel PRs on `repositories.yaml`, and #448's explicit requirement).
- This change updates YAML repository entries only and alters no module behavior or spec requirement, so `skip_specs: true` is set in `.openspec.yaml`. It fits in one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- Data: `tf/github/dan-petty/repositories.yaml` (`danielpetty.com` and `devtools` entries).
- Live GitHub after merge: `devops tf converge tf/github/dan-petty` updates the `main` rulesets of `danielpetty.com` and `devtools` with 0 destroys.
- References `dan-petty/danielpetty.com#133` and `dan-petty/devtools#126` (`Refs`, not `Closes`).

## Feasibility

- `yq '.["danielpetty.com"] | (has("required_checks") or has("code_scanning"))' tf/github/dan-petty/repositories.yaml` prints `false`.
- `yq -o=json -I=0 '.devtools | [(.required_checks | sort), (.required_checks_any_source | sort)]' tf/github/dan-petty/repositories.yaml` prints `[["Analyze (actions)","CI gate","CodeQL","PR title / Semantic PR title"],["CodeQL"]]`.
- `tests/test-tf-github-root.sh`, `tflint`, `trivy config`, `tofu validate`, and `yamllint --strict` all pass.

## Existing Tool Considered

OpenTofu v1.13.11 (MPL-2.0) and `integrations/github` v6.13.0 (MIT) via `tf/modules/github-repository` (verdict `not-applicable` in #448). The module defaults supply the required checks and CodeQL rule for `danielpetty.com` and bind `devtools` workflow checks to `15368`. No custom code is written; no internal code is deleted.
