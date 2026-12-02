## 1. Renovate base preset and docs (manifests)

- [x] 1.1 Group `uv`, `ruff`, `rumdl`, and `actionlint` across managers in `renovate/base.json`, set `separateMinorPatch: false` on `dan-petty/github-workflows` callers, and schedule `copier` weekly on Monday (`* * * * 1`).
  Verification: `$ .data/agent/scratch/node_modules/.bin/renovate-config-validator --strict renovate/base.json`
- [x] 1.2 Document the rules in `renovate/README.md` and add preset assertions in `tests/test-renovate-presets.sh`.
  Verification: `$ bash tests/test-renovate-presets.sh`
- [x] 1.3 Update `openspec/specs/renovate-copier/spec.md` and `openspec/specs/renovate-schedule/spec.md`.
  Verification: `$ openspec validate --specs --strict`
