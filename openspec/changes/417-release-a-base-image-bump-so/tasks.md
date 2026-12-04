# Tasks

## 1. Add the case of the prefix of a base image update

Kind: other. Reads: `renovate/base.json`, `renovate/k8s.json`, `tests/test-renovate-presets.sh`. Changes: `tests/test-renovate-presets.sh`.

- [ ] 1.1 In `tests/test-renovate-presets.sh`, after the case of the group `infra`, add the case `a base image update takes the fix prefix`: it reads `renovate/k8s.json` with `jq -e --slurpfile base renovate/base.json`, keeps the last rule of `.packageRules` that sets `commitMessagePrefix` and whose `matchFileNames` match `k8s/bases/cloudflared/kustomization.yaml` (a `**` of the pattern becomes `.*` in the `test`), and prints the `ok` line of the case with the text `renovate/k8s.json: a base image update takes the fix prefix of the vulnerability rule` only when that prefix equals the `vulnerabilityAlerts.commitMessagePrefix` of `renovate/base.json`; it prints the `FAIL` line with the same text and adds to `failures` otherwise, it counts the case in `cases` as each other case does, and the comment at the top of the file names the case. Then `uv run tests/test-renovate-presets.sh` prints `FAIL renovate/k8s.json: a base image update takes the fix prefix of the vulnerability rule` and `14 of 15 cases passed`, because the preset sets no prefix yet.
  - Verification: `$ uv run devops ci --check --only hooks` passes

## 2. Give a base image update the fix prefix

Kind: other. Reads: `renovate/base.json`, `renovate/k8s.json`, `tests/test-renovate-presets.sh`. Changes: `renovate/k8s.json`.

- [ ] 2.1 In `renovate/k8s.json`, add the two package rules after the rule of `pinDigests` and before the rule of the `main` branch of `argocd`: one with a `description` first, then `matchFileNames` of `["k8s/bases/**"]` and `commitMessagePrefix` of `"fix(deps):"`, and one with a `description` first, then `matchDatasources` of `["docker"]`, `matchFileNames` of `["k8s/bases/**"]`, `matchUpdateTypes` of `["minor", "patch", "digest"]` and `groupName` of `"k8s base images"`, as `jq` prints them. Then `uv run tests/test-renovate-presets.sh` prints `15 of 15 cases passed`, and `npx --yes --package renovate renovate-config-validator --strict renovate/k8s.json` prints `Config validated successfully`.
  - Verification: `$ uv run devops ci --check --only hooks` passes

## 3. Document the dependency commit that releases

Kind: other. Reads: `README.md`, `renovate/README.md`, `renovate/k8s.json`, `tests/test-renovate-presets.sh`. Changes: `README.md`, `renovate/README.md`.

- [ ] 3.1 In `README.md`, add a row to the `Releases` table after the row of `fix`, `perf` or `revert`: the first cell names the `fix(deps)` update of an image under `k8s/bases/` and the second cell names the next patch version, with each path in backticks as the other rows of the table do. In `renovate/README.md`, describe the two rules of `renovate/k8s.json` in the row of `k8s.json` of the table of the presets, which names the files that each rule reads.
  - Verification: `$ uv run devops ci --check --only hooks` passes

## Workflow follow-up

- Pending a person: the next Renovate update of an image under `k8s/bases/` after the merge, the title of its pull request and the release tag that follows (reason: a release).
- #423: the release of the cloudflared 2026.12.0 pin before 2026-12-07, which a person makes with one `fix:` commit on `main` and the merge of the release pull request.
