# Tasks

## 1. The module fields

Kind: behavior.

- [x] 1.1 Write the failing tests of the module for each field
  - Verification: `$ tests/test-github-repository-module.sh` failed on the assertions of the new fields before the code, and now prints `Success! 24 passed, 0 failed.`
- [x] 1.2 Add the fields, their defaults and their validations to `settings`, and use them in `main.tf`
  - Verification: `$ tofu -chdir=tf/modules/github-repository validate` reports `Success! The configuration is valid.`

## 2. The root keys

Kind: behavior.

- [x] 2.1 Write the failing root test with a fixture that names each new key
  - Verification: `$ tests/test-tf-github-root.sh` failed on the precondition of the output `repositories` before the code, and now prints `Success! 5 passed, 0 failed.`
- [x] 2.2 Add the keys to `allowed_keys`
  - Verification: the same command passes.

## 3. The proof and the documents

Kind: other.

- [x] 3.1 Plan a scratch root with the live values of the seven repositories
  - Verification: `Plan: 28 to import, 0 to add, 2 to change, 0 to destroy.` The two changes are the empty rule of danielpetty.com (#382) and the vulnerability alerts of github-workflows (not readable without a token).
- [x] 3.2 Pass the format and lint checks
  - Verification: `$ tofu fmt -check -recursive tf/` and `tflint --recursive --config "$PWD/.tflint.hcl"` print no finding
- [x] 3.3 List the fields in the README of the module with an example

## Follow-up

- dan-petty/infra#382: the empty required status checks rule of danielpetty.com.
- dan-petty/infra#243: the entries of the seven repositories.
