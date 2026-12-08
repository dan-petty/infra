## ADDED Requirements

### Requirement: Active quality rules are verified on devops-cli main
The root `tf/github/dan-petty` MUST read `repos/dan-petty/devops-cli/rules/branches/main?per_page=100` via `github_rest_api` and fail the plan when either `code_quality` or `code_coverage` is absent.

#### Scenario: Missing code_coverage rule fails the offline test
- **WHEN** `tests/test-tf-github-root.sh` runs `missing_code_coverage_rule_fails_the_plan` with `override_data` omitting `code_coverage`
- **THEN** `tofu test` passes the expected `postcondition` failure on `data.github_rest_api.devops_cli_main_rules`
