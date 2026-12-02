# Proposal

## Why

#238: the repository kept two redundant scripts, `scripts/bootstrap-ansible-user.sh` and `tests/test-trivyignore.sh`. `scripts/bootstrap-ansible-user.sh` repeats the Ansible play `ansible/playbooks/00_bootstrap_user.yml` that provisions the automation user through `ansible/roles/common/tasks/user.yml`, and no tracked file calls it. `tests/test-trivyignore.sh` tested the `expired_at` feature of Trivy itself; issue `#332` (`38a0fc5`) already deleted `tests/test-trivyignore.sh`, replaced `.github/workflows/ci.yml` with reusable workflow calls (`dan-petty/github-workflows` `opentofu.yml` and `lint.yml`), and removed the deleted test from the OpenTofu row of `README.md`. Deleting `scripts/bootstrap-ansible-user.sh` finishes `#238` and leaves no live tracked file naming either deleted script.

## What Changes

- Delete `scripts/bootstrap-ansible-user.sh`, because no tracked file calls it and `ansible/playbooks/00_bootstrap_user.yml` with `ansible/roles/common/tasks/user.yml` owns the automation user bootstrap.
- Confirm that `tests/test-trivyignore.sh`, its `.github/workflows/ci.yml` filter/step, and its `README.md` reference are already absent on `main` after `#332`, while `.github/workflows/ci.yml` keeps the `tofu` job calling `opentofu.yml` with `trivy-ignorefile: tf/.trivyignore.yaml`.
- Confirm with a negative `git grep` across all live tracked files (outside `openspec/changes/archive/`) that no live path names `bootstrap-ansible-user.sh` or `test-trivyignore.sh`.
- This change deletes an unused script and alters no behavior a consumer observes, so it has no spec delta and sets `skip_specs: true` in `.openspec.yaml`.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- Code: `scripts/bootstrap-ansible-user.sh` (deleted)
- Documents: none (README OpenTofu row already updated by `#332`)
- Workflows: none (`.github/workflows/ci.yml` already updated by `#332`)

## Feasibility

- On 2026-12-02 on `origin/main` (`ecf8523`), `git ls-files scripts/bootstrap-ansible-user.sh tests/test-trivyignore.sh` lists only `scripts/bootstrap-ansible-user.sh`; `tests/test-trivyignore.sh` was deleted in `38a0fc5`.
- `ansible/playbooks/00_bootstrap_user.yml:20-23` provisions the dedicated automation user via `ansible/roles/common/tasks/user.yml`, which configures the passwordless sudo rule with `visudo` validation (`ansible/roles/common/tasks/user.yml:18-25`) and authorized SSH keys (`ansible/roles/common/tasks/user.yml:35-48`).
- `git grep -n -E 'bootstrap-ansible-user|test-trivyignore' -- . ':!openspec/changes/archive'` returns zero matches once `scripts/bootstrap-ansible-user.sh` is deleted and this change is archived.
- `tests/test-ansible-collection.sh` and `ansible-lint` pass in `ghcr.io/dan-petty/devtools:1.7.2`, confirming the Ansible collection and playbooks remain valid.

## Existing Tool Considered

The Ansible play `ansible/playbooks/00_bootstrap_user.yml` and role `ansible/roles/common/tasks/user.yml` provision the automation user, and Trivy (Apache-2.0, invoked via `dan-petty/github-workflows/.github/workflows/opentofu.yml`) owns and tests `expired_at` ignore behavior upstream. This change deletes `scripts/bootstrap-ansible-user.sh` and builds no replacement code.
