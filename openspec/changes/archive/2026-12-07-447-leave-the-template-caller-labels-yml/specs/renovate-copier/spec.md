## MODIFIED Requirements

### Requirement: Renovate leaves the template callers to the copier update
The shared Renovate presets SHALL turn off the github-actions manager for the pin of `dan-petty/github-workflows` in each caller that its repository template renders (`.github/workflows/labels.yml`, `.github/workflows/pr-title.yml` and `.github/workflows/release.yml`). A pin of dan-petty/github-workflows in another workflow SHALL keep its updates.

#### Scenario: The preset names each caller of the template
- **WHEN** `tests/test-renovate-presets.sh` runs
- **THEN** the case passes that a rule of `renovate/base.json` with `enabled: false` matches the manager github-actions, the package `dan-petty/github-workflows`, `.github/workflows/labels.yml`, `.github/workflows/pr-title.yml` and `.github/workflows/release.yml`
