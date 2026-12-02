# renovate-copier Specification

## Purpose

The copier update of the repository template of dan-petty/github-workflows that each repository receives from the shared Renovate presets, so that `copier update` runs on a clean branch, and the pins of a workflow or the template of infra that Renovate leaves alone.

## Requirements

### Requirement: The copier update has its own branch
The shared Renovate presets SHALL NOT put a copier update into the group `infra` or into another group with other pins.

#### Scenario: The preset leaves the copier manager out
- **WHEN** `tests/test-renovate-presets.sh` runs
- **THEN** the case of the group infra passes: each rule that sets the group `infra` has `!copier` in `matchManagers`

### Requirement: Renovate leaves the template callers to the copier update
The shared Renovate presets SHALL turn off the github-actions manager for the pin of `dan-petty/github-workflows` in each caller that its repository template renders (`.github/workflows/pr-title.yml` and `.github/workflows/release.yml`). A pin of dan-petty/github-workflows in another workflow SHALL keep its updates.

#### Scenario: The preset names each caller of the template
- **WHEN** `tests/test-renovate-presets.sh` runs
- **THEN** the case passes that a rule of `renovate/base.json` with `enabled: false` matches the manager github-actions, the package `dan-petty/github-workflows`, `.github/workflows/pr-title.yml` and `.github/workflows/release.yml`

### Requirement: The copier update has one branch with the newest release
The shared Renovate presets SHALL give the copier manager `separateMajorMinor: false` and `separateMinorPatch: false`, so that each repository gets at most one copier update, to the newest release of the template.

#### Scenario: The preset joins the update types of the copier update
- **WHEN** `tests/test-renovate-presets.sh` runs
- **THEN** the case passes that a rule of `renovate/base.json` for the manager copier sets `separateMajorMinor` and `separateMinorPatch` to false

### Requirement: Renovate leaves the workflows and the template of infra alone
The shared Renovate presets SHALL turn off the github-actions manager and the copier manager for each form of the name of dan-petty/infra, in each file: a release of infra holds no reusable workflow and no repository template (#217).

#### Scenario: The preset turns off both managers for infra
- **WHEN** `tests/test-renovate-presets.sh` runs
- **THEN** the case passes that a rule of `renovate/base.json` with `enabled: false`, the managers github-actions and copier and no file condition matches `dan-petty/infra` and `https://github.com/dan-petty/infra.git`
