# Why

Individual repositories received multiple Renovate pull requests for the same release update (#343):

1. `astral-sh/uv` (`github-actions` `uses-with`) and `ghcr.io/astral-sh/uv` (`docker`) had no shared group in `renovate/base.json`, opening two pull requests on each release (e.g. `dan-petty/danielpetty.com#161` and `#162`). The same split affected `ruff` / `astral-sh/ruff-pre-commit`, `rumdl` / `rvben/rumdl-pre-commit`, and `kjanat/actionlint` / `docker.io/kjanat/actionlint`.
2. Every release of `dan-petty/github-workflows` opened both a `copier` template pull request and a `github-actions` workflow pull request in repositories with non-template workflow callers (`homelab#789`/`#790`, `danielpetty.com#168`/`#169`, `dreamscaper#58`/`#59`, `dotfiles#43`/`#44`, `devcontainer-features#64`/`#65`), and `separateMinorPatch: true` split minor and patch caller updates into separate branches (`infra#339` vs `#342`).

# What Changes

- Group `uv`, `ruff`, `rumdl`, and `actionlint` across managers after the ecosystem groups in `renovate/base.json`.
- Set `separateMinorPatch: false` for `github-actions` on `dan-petty/github-workflows` in `renovate/base.json`.
- Schedule `copier` weekly on Monday (`* * * * 1`, UTC) in `renovate/base.json` while keeping `copier` on its own branch.
- Update `renovate/README.md`, `tests/test-renovate-presets.sh`, `openspec/specs/renovate-copier/spec.md`, and `openspec/specs/renovate-schedule/spec.md`.

Fits in one pull request.

## Feasibility

Verified in Renovate `45.11.2` (`auto-replace.js:306` and `copier/artifacts.js:48`): `doAutoReplace` writes updated files (`github-actions`) to disk before `copier update` runs, which exits with `Destination repository is dirty; cannot continue`. Therefore `copier` must remain in its own branch.

## Existing Tool Considered

Renovate (`https://github.com/renovatebot/renovate`), AGPL-3.0, already in use as the self-hosted dependency updater (ADR 0027). Configuration in `renovate/base.json` handles grouping, branch splitting, and scheduling without any new tool or script.
