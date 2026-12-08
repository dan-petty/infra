# Tasks

## 1. Data: Update `danielpetty.com` and `devtools` entries in `repositories.yaml`

Kind: data. Reads: `tf/github/dan-petty/repositories.yaml`, `tf/modules/github-repository/variables.tf`. Changes: `tf/github/dan-petty/repositories.yaml`.

- [x] 1.1 Remove `required_checks: []` and `code_scanning: false` from `danielpetty.com` in `tf/github/dan-petty/repositories.yaml`, keeping `ruleset_allowed_merge_methods`, `ruleset_do_not_enforce_on_create`, and `ruleset_id`.
  - Verification: `$ yq '.["danielpetty.com"] | (has("required_checks") or has("code_scanning"))' tf/github/dan-petty/repositories.yaml` prints `false`.
- [x] 1.2 Update `devtools.required_checks` to `["Analyze (actions)", "CI gate", "CodeQL", "PR title / Semantic PR title"]` and `devtools.required_checks_any_source` to `["CodeQL"]`.
  - Verification: `$ yq -o=json -I=0 '.devtools | [(.required_checks | sort), (.required_checks_any_source | sort)]' tf/github/dan-petty/repositories.yaml` prints `[["Analyze (actions)","CI gate","CodeQL","PR title / Semantic PR title"],["CodeQL"]]`.

## 2. CI checks

Kind: other. Reads: `README.md` ("Checks"). Changes: none.

- [x] 2.1 Run OpenTofu, security, and YAML checks.
  - Verification: `$ tofu fmt -check -recursive tf/ && tflint --recursive --config "$PWD/.tflint.hcl" && trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' tf/github/dan-petty && tofu -chdir=tf/github/dan-petty validate && tests/test-tf-github-root.sh && tests/test-tf-github-resources.sh && yamllint --strict tf/github/dan-petty/repositories.yaml && scripts/private-data-scan.sh dir .` exits 0.

## Workflow follow-up

- Pending a person: merge the shared pull request on `tf/github/dan-petty/repositories.yaml` in `dan-petty/infra`.
- Pending an agent: after the merge, check that open PRs of `dan-petty/danielpetty.com` and `dan-petty/devtools` report `CI gate`, run `devops tf converge tf/github/dan-petty --dry-run`, post the plan in #448, run `devops tf converge tf/github/dan-petty`, verify `devops tf drift tf/github/dan-petty` exits 0, and read back rulesets `28210754` and `27755504`.
