# Proposal

## Why

Issue #544: the template workflow `.github/workflows/private-data.yml` did not pass `gitleaks-config: .gitleaks.toml` on `v0.18.x`, so `Private-data guard / Scan` failed on pull requests while `CI / Private-data guard / Scan` passed. `dan-petty/github-workflows` `v0.19.0` adds the Copier answer `gitleaks_config`.

## What Changes

- Update the Copier repository template to `v0.19.0` with `gitleaks_config: .gitleaks.toml`, which updates `.copier-answers.yml` and adds `gitleaks-config: .gitleaks.toml` to `.github/workflows/private-data.yml` (and bumps the template workflow pins to `v0.19.0`).
- No spec delta (`skip_specs: true`): CI workflow configuration update only. Fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

`Private-data guard / Scan` uses `.gitleaks.toml` and passes on pull requests targeting `main`.

## Feasibility

Confirmed on 2026-12-14 on `origin/main` (`015772f`): `copier update --vcs-ref v0.19.0 --skip-answered --defaults --data gitleaks_config=.gitleaks.toml` rendered `gitleaks-config: .gitleaks.toml` in `.github/workflows/private-data.yml`.

## Existing Tool Considered

Copier (MIT) and `dan-petty/github-workflows` `v0.19.0`, which this repository already uses. No new code is added or deleted.
