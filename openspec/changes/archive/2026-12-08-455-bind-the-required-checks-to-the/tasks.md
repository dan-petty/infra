# Tasks

## 1. Behavior: Branch rules check and check bindings

Kind: behavior. Reads: `tf/github/dan-petty/{main.tf,outputs.tf,repositories.yaml,tests/repositories.tftest.hcl}`. Changes: `tf/github/dan-petty/{main.tf,outputs.tf,repositories.yaml,tests/repositories.tftest.hcl}`.

- [x] 1.1 Add `mock_data "github_rest_api"` and failing test `missing_code_coverage_rule_fails_the_plan` in `tf/github/dan-petty/tests/repositories.tftest.hcl`.
  - Verification: `$ tests/test-tf-github-root.sh` failed on undeclared `data.github_rest_api.devops_cli_main_rules` before the implementation.
- [x] 1.2 Add `data "github_rest_api" "devops_cli_main_rules"` with its `postcondition` to `tf/github/dan-petty/main.tf`, expose `output "devops_cli_quality_rules"` in `tf/github/dan-petty/outputs.tf`, and remove GitHub Actions checks from `required_checks_any_source` in `tf/github/dan-petty/repositories.yaml`.
  - Verification: `$ tests/test-tf-github-root.sh` prints `Success! 10 passed, 0 failed.`

## 2. CI checks

Kind: other. Reads: `README.md`. Changes: none.

- [x] 2.1 Run OpenTofu, security, and YAML checks.
  - Verification: `$ tofu fmt -check -recursive tf/ && tflint --recursive --config "$PWD/.tflint.hcl" && trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' tf/github/dan-petty && tofu -chdir=tf/github/dan-petty validate && yamllint --strict tf/github/dan-petty/repositories.yaml` exits 0.

## Workflow follow-up

- Pending a person: merge the shared pull request on `tf/github/dan-petty/repositories.yaml` in `dan-petty/infra`.
- Pending an agent: after the merge, run `devops tf converge tf/github/dan-petty --dry-run`, post the plan in #455, run `devops tf converge tf/github/dan-petty`, verify `devops tf drift tf/github/dan-petty` exits 0, and read back the four rulesets via `devops gh api`.
