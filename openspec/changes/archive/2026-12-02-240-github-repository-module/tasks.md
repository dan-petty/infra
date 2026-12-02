# Tasks

## 1. The module

Kind: other.

- [x] 1.1 Add `tf/modules/github-repository` with the input `settings`, the resources and the outputs
  - Verification: `$ tofu test` in `tf/modules/github-repository` passes 11 runs offline, and the run with `visibility = "internal"` fails on the validation
- [x] 1.2 Add the example `tf/examples/github`, its `github.tfvars.example` and its lock file
  - Verification: `$ tofu init -backend=false -input=false` and `tofu validate` in `tf/examples/github` report `Success! The configuration is valid.`
- [x] 1.3 Keep the module free of a secret resource and a webhook
  - Verification: `$ grep -rEn 'github_actions_(environment_)?secret|github_repository_webhook' tf/modules/github-repository --include='*.tf'` prints no line
- [x] 1.4 Name the module and the example in the READMEs
  - Verification: `$ grep -n 'github-repository' README.md tf/modules/README.md tf/examples/README.md` prints one row or one mention in each file

## 2. The checks of the OpenTofu job

Kind: other.

- [x] 2.1 Pass the format, lint and security checks
  - Verification: `$ tofu fmt -check -recursive tf/` and `tflint --recursive --config "$PWD/.tflint.hcl"` print no finding, and `trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' --tf-vars tf/examples/github/github.tfvars.example tf/examples/github` exits 0

- [x] 2.2 Run `tofu test` of the module in the job `repository-checks` of `ci.yml`
  - Verification: `$ tests/test-github-repository-module.sh` prints `Success! 11 passed, 0 failed.`, and `check-targets` of the job `repository-checks` lists the script

## Workflow follow-up

- A consumer pins the module at the release tag that holds it (dan-petty/homelab).
