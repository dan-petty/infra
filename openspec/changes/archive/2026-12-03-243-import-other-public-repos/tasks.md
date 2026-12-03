# Tasks

## 1. The release imports

Kind: behavior.

- [x] 1.1 Write the failing tests: the output `imports` holds the release IDs, and a release with no `release_policy_id` fails the plan
  - Verification: `$ tests/test-tf-github-root.sh` failed on the key `release_policy_id` before the code, and printed `Success! 7 passed, 0 failed.` after it
- [x] 1.2 Add the key `release_policy_id`, the three import blocks and the precondition
  - Verification: `$ tofu -chdir=tf/github/dan-petty validate` prints `Success! The configuration is valid.`

## 2. The entries

Kind: other.

- [x] 2.1 Add the seven entries with the live values
  - Verification: a scratch copy of the root with no backend printed `Plan: 44 to import, 0 to add, 1 to change, 0 to destroy.`
- [x] 2.2 Pass the format, lint and security checks
  - Verification: `$ tofu fmt -check -recursive tf/`, `tflint --recursive --config "$PWD/.tflint.hcl"` and `trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml tf/github/dan-petty` print no finding

## 3. The documents

Kind: other.

- [x] 3.1 List the entries, the first plan and the steps of the owner in the README of the root
  - Verification: `$ git grep -n 'Steps of the owner' tf/github/dan-petty/README.md` prints the heading

## Follow-up

- dan-petty/infra#382: the empty rule of `danielpetty.com`.
- Pending a person: the steps in the README of the root (move `code_quality` and `code_coverage`, plan, apply the saved plan, drift check).
