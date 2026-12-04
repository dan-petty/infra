# Proposal

## Why

A digest or tag bump of an image under `k8s/bases/` lands on `main` as a `chore(deps)` commit, and the `Releases` table of `README.md` gives a `chore` commit no release of its own (#417). So a consumer that pins a release tag cannot take the new image until some other `fix` or `feat` commit lands. The pin of `docker.io/cloudflare/cloudflared` at `2026.12.0` showed this: it merged as a `chore(deps)` commit and no tag held it until a `fix` commit led to the release `v0.36.1`. The cause stays in the preset, so the next base image bump has the same gap.

## What Changes

- Add one package rule to `renovate/k8s.json` that sets `commitMessagePrefix` to `fix(deps):` for each file under k8s/bases/, so an update of a base image is a `fix(deps)` commit and release-please gives it the next patch version.
- Add one package rule to `renovate/k8s.json` that groups the Docker minor, patch and digest updates under k8s/bases/ as `k8s base images`, because a group branch takes the commit prefix of its first update.
- Add one case to `tests/test-renovate-presets.sh` that compares the prefix of the new rule with the prefix that the base preset gives a vulnerability fix, so a later edit which drops the rule fails the check.
- Add one row to the `Releases` table of `README.md` for the `fix(deps)` update of an image under k8s/bases/, and describe the two rules in the table of `renovate/README.md`.
- This change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `renovate-titles`: The k8s preset gives a base image update the fix prefix, The Releases table names the dependency commit that releases, Pending a person after the merge. The capability already holds the titles that the shared preset gives the update pull requests, and the commit prefix is the start of that title.

## Impact

- Code: `renovate/k8s.json`
- Documents: `README.md`, `renovate/README.md`
- Tests: `tests/test-renovate-presets.sh`

## Feasibility

- `read_file` of `renovate/base.json` showed that each dependency update already takes a prefix, `renovate/base.json:11:  "commitMessagePrefix": "chore(deps):",`, and that a vulnerability fix takes the one the change reuses, `renovate/base.json:30:    "commitMessagePrefix": "fix(deps):",`, so the `fix(deps)` prefix exists in the base preset and the k8s preset inherits the `chore` one.
- `read_file` of `renovate/k8s.json` showed its rules start at `renovate/k8s.json:22:  "packageRules": [` and that `grep -n commitMessagePrefix renovate/k8s.json` printed nothing, so the k8s preset sets no prefix today.
- `read_file` of `k8s/bases/cloudflared/kustomization.yaml` showed the tag and digest of a base image live in the `images:` field, `k8s/bases/cloudflared/kustomization.yaml:13:  - name: docker.io/cloudflare/cloudflared` with `k8s/bases/cloudflared/kustomization.yaml:14:    newTag: 2026.12.0@sha256:cfe98613e211b393c5dd7dfd7adc4d302a16d87d7601b5f193edf343cc1e0254`, and that file is what the `kustomize` manager reads: its default `managerFilePatterns` is `/(^|/)kustomization\.ya?ml$/` and `docker` is one of its datasources, so a rule that matches the file path and not a manager name reaches the update.
- `read_file` of `README.md` showed the `Releases` table gives `fix`, `perf` and `revert` the next patch version and gives `chore` no release of its own, so a `chore(deps)` image bump lands in no release of infra.
- `read_file` of `renovate/base.json` showed the group `container images` at `renovate/base.json:77:      "groupName": "container images"` holds each Docker minor, patch and digest update, and the function `generateBranchConfig` of the Renovate source (read at the `main` branch on 2026-12-04) assigns the config of the first upgrade to the branch with `config = {...config, ...config.upgrades[0]}`, so a base image in that group can take the prefix of an image outside `k8s/bases/`.
- `renovate-config-validator --strict` of the Renovate release that `npx --yes --package renovate` installs (run on 2026-12-04) printed `Config validated successfully against 1 file(s)` and exited 0 for `renovate/k8s.json` with the two rules of this change added, so the validator accepts both rules in a `packageRules` entry, and it accepts `commitMessagePrefix` there.
- `read_file` of `tests/test-renovate-presets.sh` showed the case of a rule reads the presets with `jq`, that the file forbids a case which compares a setting to its value at `tests/test-renovate-presets.sh:6:# compares a setting to its value.`, and that `jq -e --slurpfile base renovate/base.json` of the plan's filter exits 1 on the preset of today, so the case fails on the base and passes with the rule.
- The new case runs `jq` and `bash` on the checkout and reaches no network; `npx --yes --package renovate` needs the npm registry, so each task runs `tests/test-renovate-presets.sh` as its check, and the validator stays the proof of the spec.

## Existing Tool Considered

Renovate (AGPL-3.0, maintained, last activity 2026-12-03) sets a commit prefix per file path with a package rule and groups the updates of a folder, and the repository already extends the preset, so this change adds two rules and builds no code. release-please, which the repository also uses, gives the next patch version from the `fix` type, so no second tool is needed. The change deletes no internal code: the two rules change the preset, and `renovate/base.json` keeps `chore(deps)` as the prefix of each other dependency update.

## Dependencies

None.
