# Design

## Decisions

- **Bind workflow checks across all four entries (`devops-cli`, `devcontainer-features`, `infra`, `devtools`)**: Removing GitHub Actions checks from `required_checks_any_source` lets `required_check_integration_id = 15368` apply uniformly while retaining `CodeQL` and `Trivy` (app `57789`) in `required_checks_any_source`.
- **Use `data "github_rest_api"` on `repos/dan-petty/devops-cli/rules/branches/main?per_page=100`**: The endpoint returns active rules across all rulesets, so one postcondition detects a deleted, inactive, or stripped `quality` ruleset without hardcoding a ruleset ID.
- **Expose `output "devops_cli_quality_rules"`**: References `data.github_rest_api.devops_cli_main_rules.body` to satisfy `tflint`'s `terraform_unused_declarations` check while emitting only non-sensitive rule type names.
- **Mock `github_rest_api` in `repositories.tftest.hcl`**: Uses a literal JSON `body` string in `mock_data` and `override_data` (OpenTofu forbids function calls in mock blocks) so `tofu test` verifies the failure path offline.

## Rejected alternatives

- **Add `PR title / Semantic PR title` for #456**: Rejected because `dan-petty/github-workflows#70` is still open.
- **Declare `github_repository_ruleset` for `quality`**: Rejected because the provider drops `code_quality` and `code_coverage` on update (ADR 0041).
- **Read a hardcoded ruleset ID (`rulesets/28634383`)**: Rejected because recreating `quality` changes its ID.
- **Bind `CodeQL` or `Trivy` to `15368`**: Rejected because app `57789` reports both checks.
