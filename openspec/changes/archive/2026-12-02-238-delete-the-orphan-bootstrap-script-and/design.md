# Design

## Decisions

- **Delete `scripts/bootstrap-ansible-user.sh` and keep `ansible/playbooks/00_bootstrap_user.yml` as the single user-bootstrap path.** `scripts/bootstrap-ansible-user.sh` has no caller anywhere in the repository, and `ansible/playbooks/00_bootstrap_user.yml:20-23` includes `dan_petty.infra.common` (`ansible/roles/common/tasks/user.yml`) to create the user, configure `/etc/sudoers.d/` with `visudo -cf` validation, and deploy SSH keys.
- **Rely on the `#332` (`38a0fc5`) removal of `tests/test-trivyignore.sh`, its `.github/workflows/ci.yml` entries, and its `README.md` mention.** `origin/main` already removed `tests/test-trivyignore.sh`, switched `.github/workflows/ci.yml` to `dan-petty/github-workflows/.github/workflows/opentofu.yml` with `trivy-ignorefile: tf/.trivyignore.yaml`, and updated `README.md` (`README.md:143`, `README.md:173`), so repeating those edits is unnecessary.
- **Set `skip_specs: true` and drop the stale `ci-trivy-scan` spec delta.** Deleting an unreferenced script alters no behavior a consumer observes, and the earlier `ci-trivy-scan` draft targeted the pre-`#332` `ci.yml` steps and `mise`/`uv` commands that no longer exist.
- **Scope the negative `git grep` check to live tracked paths outside `openspec/changes/archive/`.** Frozen archive records from earlier changes (`252`, `292`, `332`) mention `tests/test-trivyignore.sh` as historical verification commands and must remain untouched.

## Rejected alternatives

- **Keep `scripts/bootstrap-ansible-user.sh` beside `ansible/playbooks/00_bootstrap_user.yml`.** The script has zero callers and duplicates user, sudoers, and SSH key setup already handled by `ansible/roles/common/tasks/user.yml`.
- **Re-apply the old `.github/workflows/ci.yml` patch from before `#332`.** `38a0fc5` already removed `tests/test-trivyignore.sh` and migrated `ci.yml` to reusable workflows; keeping `origin/main`'s `.github/workflows/ci.yml` avoids reverting `#332`/`#339`.
- **Promote the stale `ci-trivy-scan` spec into `openspec/specs/`.** It describes deleted `ci.yml` step names and retired `uv run devops ci` commands, and `openspec/config.yaml` specifies `skip_specs: true` when no consumer-observable behavior changes.

## Security

This change deletes an unused shell script and updates planning records; it introduces no host, address, credential, or trust boundary change. `scripts/private-data-scan.sh dir .` and `tests/test-private-data-scan.sh` verify the repository contains no private data.
