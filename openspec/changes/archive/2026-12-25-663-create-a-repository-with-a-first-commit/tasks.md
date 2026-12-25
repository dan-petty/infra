# Tasks

## 1. The module

Kind: OpenTofu.

- [x] 1.1 Set `auto_init` and `license_template`, and ignore later changes of both
  - Verification: `$ tests/test-github-repository-module.sh`
- [x] 1.2 Plan the live roots of dan-petty/homelab with the module of the branch, and read that no repository changes
  - Verification: `$ argo -n devops submit --from cronwf/github-settings-drift -p ref=<branch>`

## 2. Documents

Kind: documents.

- [x] 2.1 Say in the README of the module what a new repository holds
  - Verification: `$ grep -n auto_init tf/modules/github-repository/README.md`
