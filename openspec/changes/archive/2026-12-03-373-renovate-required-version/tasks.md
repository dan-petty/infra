# Tasks

## 1. The preset rule and the bounds

Kind: behavior.

- [x] 1.1 Write the failing cases in `tests/test-renovate-presets.sh`
  - Verification: `$ tests/test-renovate-presets.sh` printed `11 of 13 cases passed` and two `FAIL` lines before the change
- [x] 1.2 Add the rule to `renovate/base.json`, remove the rule for `tf/github/**` from `.github/renovate.json`, and set the bound `>= 1.13.11` in the ten `versions.tf` files
  - Verification: `$ tests/test-renovate-presets.sh` prints `13 of 13 cases passed`

## 2. The documents

Kind: other.

- [x] 2.1 Update `renovate/README.md` and the README of `tf/github/dan-petty`
  - Verification: `$ git grep -n required_version -- '*.md' ':!CHANGELOG.md' ':!openspec'` shows both texts

## Follow-up

- Pending a person: read the dependency dashboard after the merge. No pull request raises `required_version`.
