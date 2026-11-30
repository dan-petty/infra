## Purpose
The OpenTofu job of ci.yml scans each example with trivy config and the ignore file of the job, and no tracked path outside the archive names a script that the change deletes.

## ADDED Requirements

### Requirement: The OpenTofu job keeps the scan and no path outside the archive names the deleted scripts
The job `OpenTofu` SHALL keep the step `Scan each example with trivy config`, which scans each example of `tf/examples/` with `tf/.trivyignore.yaml`, and SHALL run no local test of the `expired_at` behavior of an ignore entry, because Trivy owns that behavior. No tracked path outside `openspec/changes/archive/` SHALL name `tests/test-trivyignore.sh` or `scripts/bootstrap-ansible-user.sh`, and `.github/workflows/ci.yml` MUST pass actionlint and zizmor.

#### Scenario: The edited workflow passes its validators
- **WHEN** `uv run devops ci --check --only actionlint,zizmor` validates `.github/workflows/ci.yml`.
- **THEN** The check exits 0 and reports no actionlint or zizmor finding.
