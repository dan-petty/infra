# Design

- Multi-manager tool groups (`uv`, `ruff`, `rumdl`, `actionlint`) are placed after the ecosystem group rules (`container images`, `python dependencies`, `pre-commit hooks`) in `renovate/base.json` so Renovate's last-match precedence assigns both package forms to the tool's group.
- `dan-petty/github-workflows` workflow callers (`github-actions`) use `separateMinorPatch: false` so minor and patch updates share one branch instead of opening concurrent `0.x` and `0.7.x` branches.
- `copier` remains separate from `github-actions` (rejected: grouping `copier` with `github-actions`, because Renovate `45.11.2` `doAutoReplace` writes modified workflow files to disk before `copier update`, failing with `Destination repository is dirty`). Scheduling `copier` on `* * * * 1` (Monday UTC) batches mid-week workflow-only releases into one weekly template update instead of opening a second pull request on every mid-week release.
