# Design

## Decisions

- **Use module defaults for `danielpetty.com`**: Removing `required_checks: []` and `code_scanning: false` inherits `CI gate`, `PR title / Semantic PR title` (integration `15368`), and `CodeQL` (`errors`, `high_or_higher`), matching `github-workflows`.
- **Replace `devtools` per-job checks with `CI gate`**: `CI gate` covers `release`, `test`, `push`, `verify`, and `publish`, so removing `Find the release`, `Build, test and scan (linux/amd64)`, `Build, test and scan (linux/arm64)`, and report-only `Trivy` avoids ruleset edits when job legs change.
- **Keep only `CodeQL` in `devtools.required_checks_any_source`**: Updated from the older draft of #448 to align with #455, which confirmed `Analyze (actions)` is reported by GitHub Actions (`15368`) rather than `57789`, and removing `Trivy` because `required_checks_any_source` may only list entries present in `required_checks`.
- **Share the open pull request on `tf/github/dan-petty/repositories.yaml`**: Required by the owner decision of 2026-12-01 and the #448 spec.

## Rejected alternatives

- **Keep individual job checks alongside `CI gate`**: Rejected because each new CI leg would require a ruleset update.
- **Keep `Analyze (actions)` in `devtools.required_checks_any_source`**: Rejected because #455 binds `Analyze (actions)` to GitHub Actions integration `15368` across both `infra` and `devtools`.
- **Add `code_quality` to `main` ruleset**: Rejected because `integrations/github` v6.13.0 does not support it (ADR 0041).
