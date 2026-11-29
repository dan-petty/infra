# Tasks

## 1. Remove the Trivy expiry test step and its path filter from CI

Kind: other. Reads: `.github/workflows/ci.yml`. Changes: `.github/workflows/ci.yml`.

- [ ] 1.1 Edit `.github/workflows/ci.yml` to delete the step `Test trivyignore expiry behavior` at `.github/workflows/ci.yml:322:- name: Test trivyignore expiry behavior` with its `run` line at `.github/workflows/ci.yml:324:run: mise exec -- tests/test-trivyignore.sh`, and to delete the filter line at `.github/workflows/ci.yml:81:tests/test-trivyignore.sh`. Keep the step at `.github/workflows/ci.yml:308:- name: Scan each example with trivy config` with `.github/workflows/ci.yml:319:--ignorefile tf/.trivyignore.yaml`, and keep the filter entries `.github/workflows/ci.yml:80:.tflint.hcl` and `.github/workflows/ci.yml:82:tf/**`
  - Verification: `$ uv run devops ci --check --only actionlint,zizmor` passes

## 2. Drop the deleted test from the OpenTofu row of the README

Kind: other. Reads: `README.md`. Changes: `README.md`.

- [ ] 2.1 Edit `README.md` to remove the trailing clause `mise exec -- tests/test-trivyignore.sh` from the OpenTofu row at `README.md:179:| OpenTofu |`, so the row lists only the commands that the job `OpenTofu` runs. Leave the shellcheck row at `README.md:183:| shellcheck |` unchanged, because it lints the `.sh` files that remain
  - Verification: `$ uv run devops ci docs` passes
- [ ] 2.2 Edit `README.md` to drop `mise exec -- tests/test-trivyignore.sh` from the OpenTofu row of the Checks table
  - Verification: `$ uv run devops ci docs` passes

## 3. Delete the Trivy expiry test script and prove that no live path names it

Kind: other. Reads: `tests/test-trivyignore.sh`, `.github/workflows/ci.yml`, `README.md`. Changes: `tests/test-trivyignore.sh`.

- [ ] 3.1 Delete `tests/test-trivyignore.sh`, whose cases at `tests/test-trivyignore.sh:40:expect 0 unexpired "2099-01-01"` and `tests/test-trivyignore.sh:41:expect 1 expired "2020-01-01"` compare the exit code of `trivy config` for an ignore entry. Groups 1 and 2 remove the other live naming lines, so the grep of the verify names every tracked root entry and the live paths of `openspec` and exits 0 only when no live file names the deleted path; the one line that stays is the frozen record of merged change #252 in the archive folder, which no group may change
  - Verification: `$ ! git grep -n -I -F test-trivyignore.sh .devops .github .gitignore .gitleaks.toml .pre-commit-config.yaml .release-please-manifest.json .tflint.hcl .yamllint.yaml AGENTS.md CHANGELOG.md CLAUDE.md GEMINI.md LICENSE README.md ansible charts docs github helm k8s mise.lock mise.toml openspec/changes/166-update-the-images-of-a-service openspec/changes/169-use-one-mise-data-folder-for openspec/changes/174-keep-the-container-start-series-of openspec/changes/175-hold-the-pages-and-collaborator-settings openspec/changes/239-keep-renovate-titles-of-docker-hub openspec/config.yaml openspec/specs pyproject.toml release-please-config.json renovate scripts tests tf uv.lock version.txt` passes

## 4. Delete the orphan bootstrap script and prove that no live path names it

Kind: other. Reads: `scripts/bootstrap-ansible-user.sh`, `ansible/playbooks/00_bootstrap_user.yml`, `ansible/roles/common/tasks/user.yml`. Changes: `scripts/bootstrap-ansible-user.sh`.

- [ ] 4.1 Delete `scripts/bootstrap-ansible-user.sh`, which repeats the play: the play at `ansible/playbooks/00_bootstrap_user.yml:20:- name: Provision dedicated ansible automation user` includes the role at `ansible/playbooks/00_bootstrap_user.yml:22:name: dan_petty.infra.common`, and that role writes the sudo rule at `ansible/roles/common/tasks/user.yml:21:ALL=(ALL) NOPASSWD:ALL` and provisions the user. The grep of the verify names every tracked root entry and the live paths of `openspec`, so it exits 0 only when no live file names the deleted path
  - Verification: `$ ! git grep -n -I -F bootstrap-ansible-user.sh .devops .github .gitignore .gitleaks.toml .pre-commit-config.yaml .release-please-manifest.json .tflint.hcl .yamllint.yaml AGENTS.md CHANGELOG.md CLAUDE.md GEMINI.md LICENSE README.md ansible charts docs github helm k8s mise.lock mise.toml openspec/changes/166-update-the-images-of-a-service openspec/changes/169-use-one-mise-data-folder-for openspec/changes/174-keep-the-container-start-series-of openspec/changes/175-hold-the-pages-and-collaborator-settings openspec/changes/239-keep-renovate-titles-of-docker-hub openspec/config.yaml openspec/specs pyproject.toml release-please-config.json renovate scripts tests tf uv.lock version.txt` passes
