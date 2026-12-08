# Tasks

## 1. Behavior: Optional module inputs for Pages, github-pages and collaborators

Kind: behavior. Reads: `tf/modules/github-repository/{main.tf,variables.tf,github-repository.tftest.hcl}`. Changes: `tf/modules/github-repository/{main.tf,variables.tf,github-repository.tftest.hcl}`.

- [x] 1.1 Write failing tests in `tf/modules/github-repository/github-repository.tftest.hcl` for `pages`, `github_pages`, `collaborators`, and their validations.
  - Verification: `$ tests/test-github-repository-module.sh` failed before the implementation.
- [x] 1.2 Add `pages`, `github_pages`, and `collaborators` to `tf/modules/github-repository/{variables.tf,main.tf}`, add `pages` to `ignore_changes` of `github_repository.this`, and verify all module tests pass.
  - Verification: `$ tests/test-github-repository-module.sh` prints `Success! 33 passed, 0 failed.`

## 2. Behavior: Root imports and devops-cli entry

Kind: behavior. Reads: `tf/github/dan-petty/{main.tf,outputs.tf,repositories.yaml,tests/repositories.tftest.hcl}`. Changes: `tf/github/dan-petty/{main.tf,outputs.tf,repositories.yaml,tests/repositories.tftest.hcl,tests/fixtures/}`.

- [x] 2.1 Write failing root tests and fixtures (`pages-collaborators.yaml`, `github-pages-without-policy.yaml`) in `tf/github/dan-petty/tests/repositories.tftest.hcl`.
  - Verification: `$ tests/test-tf-github-root.sh` failed before the root implementation.
- [x] 2.2 Add `allowed_keys`, `imports`, `import` blocks, the `github_pages_policy_id` precondition, and the live `devops-cli` settings in `tf/github/dan-petty/{main.tf,outputs.tf,repositories.yaml}`.
  - Verification: `$ tests/test-tf-github-root.sh` prints `Success! 9 passed, 0 failed.`

## 3. Documents and CI checks

Kind: docs. Reads: `tf/modules/github-repository/README.md`, `tf/github/dan-petty/README.md`, `README.md`. Changes: `tf/modules/github-repository/README.md`, `tf/github/dan-petty/README.md`.

- [x] 3.1 Update `tf/modules/github-repository/README.md` and `tf/github/dan-petty/README.md` for `pages`, `github_pages`, `github_pages_policy_id`, and `collaborators`.
  - Verification: `$ git grep -n 'github_pages_policy_id' tf/github/dan-petty/README.md` prints the documentation lines.
- [x] 3.2 Run formatting, linting, security, and private-data checks for OpenTofu and YAML.
  - Verification: `$ tofu fmt -check -recursive tf/ && tflint --recursive --config "$PWD/.tflint.hcl" && trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' tf/github/dan-petty && trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' --tf-vars tf/examples/github/github.tfvars.example tf/examples/github && tests/test-tf-github-resources.sh && tests/test-private-data-scan.sh && scripts/private-data-scan.sh dir . && yamllint --strict tf/github/dan-petty/repositories.yaml` exits 0.

## Workflow follow-up

- Pending a person: merge the pull request of this item in `dan-petty/infra`.
- Pending an agent: after the merge, run `devops tf converge tf/github/dan-petty --dry-run`, post the plan in #428, run `devops tf converge tf/github/dan-petty`, and run `devops tf drift tf/github/dan-petty`.
