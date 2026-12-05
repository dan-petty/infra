# Tasks

## 1. Add the case of the prefix of a base image update

Kind: other. Reads: `renovate/base.json`, `renovate/k8s.json`, `tests/test-renovate-presets.sh`. Changes: `tests/test-renovate-presets.sh`.

- [x] 1.1 In `tests/test-renovate-presets.sh`, after the case of the group `infra`, add the case `a base image update takes the fix prefix`: it reads `renovate/k8s.json` with `jq -e --slurpfile base renovate/base.json`, keeps the last rule of `.packageRules` that sets `commitMessagePrefix` and whose `matchFileNames` match `k8s/bases/cloudflared/kustomization.yaml` (a `**` of the pattern becomes `.*` in the `test`), and prints the `ok` line of the case with the text `renovate/k8s.json: a base image update takes the fix prefix of the vulnerability rule` only when that prefix equals the `vulnerabilityAlerts.commitMessagePrefix` of `renovate/base.json`; it prints the `FAIL` line with the same text and adds to `failures` otherwise, it counts the case in `cases` as each other case does, and the comment at the top of the file names the case. Before task 2.1, `tests/test-renovate-presets.sh` prints `FAIL renovate/k8s.json: a base image update takes the fix prefix of the vulnerability rule`, because the preset sets no prefix yet.
  - Verification: `$ tests/test-renovate-presets.sh` fails with that line before task 2.1

## 2. Give a base image update the fix prefix

Kind: other. Reads: `renovate/base.json`, `renovate/k8s.json`, `tests/test-renovate-presets.sh`. Changes: `renovate/k8s.json`.

- [x] 2.1 In `renovate/k8s.json`, add the two package rules after the rule of `pinDigests` and before the rule of the `main` branch of `argocd`: one with a `description` first, then `matchFileNames` of `["k8s/bases/**"]` and `commitMessagePrefix` of `"fix(deps):"`, and one with a `description` first, then `matchDatasources` of `["docker"]`, `matchFileNames` of `["k8s/bases/**"]`, `matchUpdateTypes` of `["minor", "patch", "digest"]` and `groupName` of `"k8s base images"`, as `jq` prints them. Then `tests/test-renovate-presets.sh` prints the `ok` line of the case of task 1.1 and passes every case, and `npx --yes --package renovate renovate-config-validator --strict renovate/k8s.json` prints `Config validated successfully`.
  - Verification: `$ tests/test-renovate-presets.sh` passes

## 3. Document the dependency commit that releases

Kind: other. Reads: `README.md`, `renovate/README.md`, `renovate/k8s.json`, `tests/test-renovate-presets.sh`. Changes: `README.md`, `renovate/README.md`.

- [x] 3.1 In `README.md`, add a row to the `Releases` table after the row of `fix`, `perf` or `revert`: the first cell reads "`fix(deps)` update of an image under `k8s/bases/`" and the second cell names the next patch version, with each path in backticks as the other rows of the table do. In `renovate/README.md`, describe the two rules of `renovate/k8s.json` in the row of `k8s.json` of the table of the presets, which names the files that each rule reads.
  - Verification: `$ scripts/private-data-scan.sh dir . && grep -nF 'update of an image under' README.md` prints the row and exits 0

## Workflow follow-up

- The next Renovate update of an image under `k8s/bases/` after the merge: an agent reads the title of its pull request with `devops gh pr view <number> -R dan-petty/infra --json title` and checks that it starts with `fix(deps):`. The release pull request of release-please that follows holds the new pin. Renovate must open that pull request first, so no task can run this check in this pull request.
