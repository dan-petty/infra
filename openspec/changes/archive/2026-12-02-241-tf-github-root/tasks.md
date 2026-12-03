# Tasks

## 1. The root and its unknown-key guard

Kind: behavior.

- [x] 1.1 Write the failing test of the root: the empty file, a file with known keys, and a file with an unknown key
  - Verification: `$ tests/test-tf-github-root.sh` failed before the root existed, and now prints `Success! 3 passed, 0 failed.`
- [x] 1.2 Add `tf/github/dan-petty` with the exact versions, the lock file, the backend, the module call, `repositories.yaml` and the output `repositories` with its precondition
  - Verification: `$ tofu -chdir=tf/github/dan-petty init -backend=false -input=false -lockfile=readonly` and `tofu -chdir=tf/github/dan-petty validate` report `Success! The configuration is valid.`
- [x] 1.3 Write the failing test of the guard, then add `tests/test-tf-github-resources.sh`
  - Verification: `$ tests/test-tf-github-resources.sh` prints `No direct secret or webhook resource under tf/.`, and a tracked file under `tf/` with `resource "github_actions_secret"` makes it exit 1

## 2. The checks of CI

Kind: other.

- [x] 2.1 Add the root to `examples` of the job `tofu`, and the two scripts to `check-targets` of the job `repository-checks`
  - Verification: `$ trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' tf/github/dan-petty` exits 0
- [x] 2.2 Pass the format and lint checks
  - Verification: `$ tofu fmt -check -recursive tf/` and `tflint --recursive --config "$PWD/.tflint.hcl"` print no finding

## 3. The documents

Kind: other.

- [x] 3.1 Name the folder and the checks in the READMEs, and add the README of the root with the commands of the owner
  - Verification: `$ git grep -n 'tf/github' README.md` prints the layout row and the OpenTofu row
- [x] 3.2 Stop Renovate from changing the exact `required_version` of the root
  - Verification: `$ jq -e '.packageRules[0].matchFileNames == ["tf/github/**"]' .github/renovate.json` prints `true`

## Follow-up

- The private root of dan-petty/homelab (dan-petty/homelab#643).
- The entries of `repositories.yaml` (dan-petty/infra#242 and dan-petty/infra#243).
- Pending a person: run the plan and the apply of the root by hand (README of the root, "Plan and apply by the owner"). The plan and the apply need the kubeconfig of the cluster and a token of the owner, so no check of this change runs them.
