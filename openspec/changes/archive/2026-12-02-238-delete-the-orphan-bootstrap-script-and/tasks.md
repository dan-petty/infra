# Tasks

## 1. Delete the orphan bootstrap script

Kind: deletion. Reads: `scripts/bootstrap-ansible-user.sh`, `ansible/playbooks/00_bootstrap_user.yml`, `ansible/roles/common/tasks/user.yml`. Changes: `scripts/bootstrap-ansible-user.sh`.

- [x] 1.1 Delete `scripts/bootstrap-ansible-user.sh`, leaving `ansible/playbooks/00_bootstrap_user.yml` (`ansible/roles/common/tasks/user.yml`) as the single automation-user bootstrap path
  - Verification: `$ git ls-files scripts/bootstrap-ansible-user.sh | wc -l` outputs `0`
- [x] 1.2 Verify the Ansible collection, playbooks, and repository lint/private-data checks pass after the deletion
  - Verification: `$ podman run --rm -v "$PWD":/w -w /w ghcr.io/dan-petty/devtools:1.7.2 sh -c "cd ansible && ansible-lint && cd .. && tests/test-ansible-collection.sh && scripts/private-data-scan.sh dir . && tests/test-private-data-scan.sh && git ls-files -z '*.sh' | xargs -0 -r shellcheck && git ls-files -z '*.yaml' '*.yml' | xargs -0 -r yamllint --strict"` passes

## 2. Confirm no live tracked path names either deleted script

Kind: other. Reads: `.github/workflows/ci.yml`, `README.md`, `openspec/`. Changes: none (already updated by `#332`).

- [x] 2.1 Confirm `tests/test-trivyignore.sh` is absent and no live tracked file outside `openspec/changes/archive/` names `bootstrap-ansible-user.sh` or `test-trivyignore.sh`
  - Verification: `$ ! git grep -n -I -E 'bootstrap-ansible-user\.sh|test-trivyignore\.sh' -- . ':!openspec/changes/archive'` passes
