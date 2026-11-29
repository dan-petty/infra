# Proposal

## Why

The repository keeps two scripts that no consumer needs. `scripts/bootstrap-ansible-user.sh` repeats the Ansible play that provisions the automation user, and no tracked file names it. `tests/test-trivyignore.sh` tests the `expired_at` feature of Trivy itself, while the job `OpenTofu` of `.github/workflows/ci.yml` runs it and `README.md` names it. Issue #238 asks the repository to delete both scripts, rely on the play and on Trivy, and leave no live tracked file that names them.

## What Changes

- Delete `scripts/bootstrap-ansible-user.sh`, because no tracked file names it and the Ansible play provisions the automation user through its role.
- Delete the step `Test trivyignore expiry behavior` and the filter entry `tests/test-trivyignore.sh` from `.github/workflows/ci.yml`.
- Delete `tests/test-trivyignore.sh`, because Trivy owns the `expired_at` behavior of an ignore entry and tests it upstream.
- Drop the command `mise exec -- tests/test-trivyignore.sh` from the OpenTofu row of `README.md`.
- Keep the step `Scan each example with trivy config` in the job `OpenTofu`, so an expired ignore entry reports its finding again on the next run.
- Prove with a negative grep that no tracked file names either deleted script; each grep lists every tracked root entry and the live paths of `openspec`.
- Add the capability `ci-trivy-scan`, whose requirement states that the job `OpenTofu` keeps the scan, that no tracked file names the deleted scripts, and that the workflow passes actionlint and zizmor.
- The change fits one pull request.

## Capabilities

### New Capabilities

- `ci-trivy-scan`: The OpenTofu job keeps the scan and no path outside the archive names the deleted scripts

### Modified Capabilities

None.

## Impact

- Code: `.github/workflows/ci.yml`, `scripts/bootstrap-ansible-user.sh`
- Documents: `README.md`
- Tests: `tests/test-trivyignore.sh`

## Feasibility

- `probes` says "The path `scripts/bootstrap-ansible-user.sh` is a file of the staging commit." and "The path `tests/test-trivyignore.sh` is a file of the staging commit.", so both scripts that the issue deletes exist at the staged commit.
- `probes` says "The path `.github/workflows/ci.yml` is a file of the staging commit." and "The path `README.md` is a file of the staging commit.", so the two edited files exist at the staged commit.
- `probes` says "The path `00_bootstrap_user.yml` is no file at the root of the staging commit. These files of the commit are candidates: `ansible/playbooks/00_bootstrap_user.yml`. No commit in the history deleted or renamed it.", so the play that keeps the user bootstrap sits at `ansible/playbooks/00_bootstrap_user.yml`.
- `references` for `test-trivyignore.sh` answered `files 4, lines 5`, at `tests/test-trivyignore.sh:3:and reports the finding once an entry has expired`, `README.md:179:| OpenTofu |`, `.github/workflows/ci.yml:81:tests/test-trivyignore.sh`, `.github/workflows/ci.yml:324:run: mise exec -- tests/test-trivyignore.sh` and `openspec/changes/archive/2026-11-28-252-renew-the-gcp-0057-judgment-to/tasks.md:8:mise exec -- tests/test-trivyignore.sh && mise exec -- tests/test-private-data-scan.sh`, so 4 live naming lines leave with groups 1 to 3 and 1 line sits in a frozen archive record.
- The finding `criterion_dropped` at the criterion "Both scripts are deleted, and no file names them." is answered for every path that a group may change: groups 1 to 3 remove the live lines at `tests/test-trivyignore.sh:40:expect 0 unexpired "2099-01-01"`, `README.md:179:| OpenTofu |`, `.github/workflows/ci.yml:81:tests/test-trivyignore.sh` and `.github/workflows/ci.yml:324:run: mise exec -- tests/test-trivyignore.sh`, and the fifth line sits at `openspec/changes/archive/2026-11-28-252-renew-the-gcp-0057-judgment-to/tasks.md:8:mise exec -- tests/test-trivyignore.sh && mise exec -- tests/test-private-data-scan.sh`, a path under `openspec/changes` that no group may change or create, so the criterion holds for every tracked path outside that one frozen record of a merged change.
- The finding `verify_form` at group 3 is answered: the greps of groups 3 and 4 name every tracked root entry and the live paths of `openspec` (`openspec/config.yaml`, `openspec/specs` and the 5 open change folders), so `openspec` is no longer omitted, and each grep exits 0 only when no live tracked path names the deleted script; the single path left out is the frozen archive folder that holds the record of change #252.
- `references` for `bootstrap-ansible-user.sh` answered `files 1, lines 1`, at `scripts/bootstrap-ansible-user.sh:2:Provision dedicated Ansible user on a Debian node`, so the deletion of group 4 leaves no naming line anywhere, in the live tree or in the archive.
- `read_file` of `.github/workflows/ci.yml` lines 74-90 shows the filter at `.github/workflows/ci.yml:81:tests/test-trivyignore.sh` between `.github/workflows/ci.yml:80:.tflint.hcl` and `.github/workflows/ci.yml:82:tf/**`, and lines 298-332 show the kept scan at `.github/workflows/ci.yml:308:- name: Scan each example with trivy config` with `.github/workflows/ci.yml:319:--ignorefile tf/.trivyignore.yaml` and the step to delete at `.github/workflows/ci.yml:322:- name: Test trivyignore expiry behavior` with `.github/workflows/ci.yml:324:run: mise exec -- tests/test-trivyignore.sh`.
- `read_file` of `README.md` lines 174-184 shows the OpenTofu row at `README.md:179:| OpenTofu |` ending with the command that runs the deleted test, and the shellcheck row at `README.md:183:| shellcheck |`, which lints each tracked `.sh` file from `git ls-files`, so the two deletions leave no lint failure.
- `read_file` of `ansible/playbooks/00_bootstrap_user.yml` shows the task at `ansible/playbooks/00_bootstrap_user.yml:20:- name: Provision dedicated ansible automation user`, which includes the role at `ansible/playbooks/00_bootstrap_user.yml:22:name: dan_petty.infra.common`, so the play keeps the user bootstrap that the deleted script repeats.
- `read_file` of `ansible/roles/common/tasks/user.yml` lines 10-30 shows the sudo rule at `ansible/roles/common/tasks/user.yml:21:ALL=(ALL) NOPASSWD:ALL` with `validate: "/usr/sbin/visudo -cf %s"`, so the role keeps the policy that the deleted script wrote by hand.
- `list_files` of the root lists 31 entries, so each negative grep names those 31 entries, with `openspec` named by its live subpaths instead of the whole folder.
- The two negative greps name `pyproject.toml`, a security trigger path, so the plan carries a non-blank `security` text.
- The commands introduce no program of their own: `uv run devops ci --check --only actionlint,zizmor` needs `actionlint` and `zizmor`, `uv run devops ci docs` needs `uv` and `devops`, and each `! git grep` verify needs `git`; the Runner capabilities list `uv`, `devops`, `git`, `actionlint` and `zizmor` as image tools with no `NOT_IN_RUNNER` entry for them, so the default image runs them with no extra pod setting.
- The plan calls no function whose arguments need a checkout, a client or a network: it edits and deletes files.
- First checks against the real system: `uv run devops ci --check --only actionlint,zizmor` for the edited workflow, `uv run devops ci docs` for the edited `README.md`, and the two `! git grep` verifies over every tracked path except the frozen archive record.
- `find_issues` for `trivyignore` lists this issue as `#238 open refactor(ci): delete the orphan bootstrap script and Trivy test` beside the open items #185, #251, #183, #182, #240, #174 and #241; the plan edits no ignore file and adds no Terraform module, so it shares no changed path with them.
- `find_issues` for `bootstrap-ansible-user` lists only this issue as `#238 open refactor(ci): delete the orphan bootstrap script and Trivy test`, so no other open item changes the script that the plan deletes.

## Existing Tool Considered

The Ansible play `ansible/playbooks/00_bootstrap_user.yml` and its role `ansible/roles/common/tasks/user.yml` provision the automation user, and Trivy (Apache-2.0) owns and tests the `expired_at` behavior of an ignore entry upstream, so the change deletes two scripts and builds no replacement code.

## Dependencies

None.
