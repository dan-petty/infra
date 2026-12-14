# Design

## Decision

Adopt `dan-petty/github-workflows` `v0.19.0` through `copier update --data gitleaks_config=.gitleaks.toml` so Copier preserves `gitleaks-config: .gitleaks.toml` on every future template update.

## Rejected Alternatives

- Hand-editing `.github/workflows/private-data.yml`: Copier owns that file and would overwrite the edit on the next Renovate update.
