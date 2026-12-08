# Proposal

## Why

`renovate/k8s.json` sets `pinDigests: true` for the `argocd` manager, but that manager can write a digest only for an entry of `kustomize.images`: a git source and an OCI Helm chart have no field for a digest, so Renovate plans a pin that fails in auto-replace (`Digest is not updated`) and each such branch ends with `update failure` (#458). The triage of 2026-12-06 saw two such branches in one consumer repository: `chore(deps): pin dan-petty/infra to b94d8e4` and `chore(deps): pin dependencies (ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set, .../gha-runner-scale-set-controller)`.

## What Changes

- Replace the one package rule at `renovate/k8s.json:29-34` with two rules. Rule A sets `matchManagers: ["kubernetes", "helm-values"]`, `matchCurrentValue: "/.+/"` and `pinDigests: true`, and keeps the pins of those managers. Rule B sets `matchManagers: ["argocd"]`, `matchDatasources: ["docker"]`, `matchCurrentValue: "/.+/"`, `matchJsonata: ["$exists(replaceString)"]` and `pinDigests: true`, so only a `kustomize.images` entry, the one `argocd` dependency that carries a `replaceString`, receives a digest pin. Each rule carries a `description` that gives its reason.
- Correct the `k8s.json` row of `renovate/README.md:10` and the requirement `The Kubernetes managers pin the digest of an image` of `openspec/specs/renovate-image-pins/spec.md:9-10` (through this change) so that both say that the `argocd` manager pins only the digest of a `kustomize.images` entry.
- Add no case to `tests/test-renovate-presets.sh`: no case of that script compares a setting to its value (#407), and the proof of the result is the Renovate lookup dry run of the acceptance criteria.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `renovate-image-pins`: The requirement `The Kubernetes managers pin the digest of an image` names the managers that pin a digest and the rule that does it, so the split rule changes it.

## Impact

- Config: `renovate/k8s.json`
- Documents: `renovate/README.md`; the requirement of `openspec/specs/renovate-image-pins/spec.md` changes through this change
- Checks: `tests/test-renovate-presets.sh` keeps passing, and no file of it changes

## Feasibility

- `read_file` of `renovate/k8s.json` lines 29-34 showed one package rule with `matchManagers: ["kubernetes", "helm-values", "argocd"]`, `matchCurrentValue: "/.+/"` and `pinDigests: true`, which the issue names as the rule of #408 with the `matchCurrentValue` of #422.
- The source of Renovate at tag `45.16.2`: `lib/modules/manager/argocd/extract.ts:93-100` gives a git source the datasource `git-tags` and no `replaceString`, `:59-70` and `:84-91` give an OCI Helm chart the dependency of `getOciChartDep`, `:73-80` gives a chart of a Helm repository the datasource `helm`, and `:142` gives an entry of `kustomize.images` the dependency of `getDep`.
- `lib/modules/manager/helmv3/oci.ts:39-42` calls `getDep` with `specifyReplaceString: false`, so an OCI Helm chart carries no `replaceString`, and `:47-51` sets `pinDigests: false` because the version field cannot hold a digest.
- `lib/modules/manager/dockerfile/extract.ts:183` defaults `specifyReplaceString` to true, and `:239-241` and `:247-250` then set `replaceString` and `autoReplaceStringTemplate`, so an entry of `kustomize.images` carries both.
- `lib/workers/repository/process/fetch.ts:97-101` merges the extracted dependency into the package file config and applies the package rules to that merged config, so the preset rule overrides the `pinDigests: false` of the manager; `lib/util/package-rules/jsonata.ts:27` evaluates each `matchJsonata` expression against the same config, which holds `replaceString`, and the documentation of `packageRules.matchJsonata` (`docs/usage/configuration-options.md:3795-3813` of the same tag) gives `$exists(deprecationMessage)` as an example of an expression over a dependency field.
- `lib/workers/repository/process/lookup/index.ts:610-613` skips a pin only for `digestPinningUnsupported`; `lib/modules/manager/custom/utils.ts:60-63` sets that field for the dependencies of a custom manager only, and `lib/modules/manager/types.ts:296-299` records that no package rule can set it. The `argocd` manager sets it for no dependency, so a pin of a git source or of an OCI Helm chart reaches auto-replace and fails.
- `npx --yes --package renovate@45.16.2 -- renovate-config-validator --strict` on the two rules printed `Config validated successfully against 1 file(s)` and exited 0.
- `LOG_LEVEL=debug npx --yes --package renovate@45.16.2 -- renovate --platform=local --dry-run=lookup` on the fixture of the acceptance criteria with the preset of `main` (`586cc4c`) planned a `pinDigest` update for `https://github.com/dan-petty/infra` with `newDigest` `b94d8e499b3b3b41f2532ac22caabec935d7c94c` and one for `ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set-controller`, which reproduces the two failing branches of the issue.
- The same dry run with the two rules planned no `pinDigest` update for those two dependencies, one for the `kustomize.images` entry `nginx` and one for `image: nginx:1.25` of the Deployment, which is the result the acceptance criteria ask for.
- The local platform of Renovate 45.16.2 read the fixture of a plain directory, whose files it lists with `glob`, and printed `Found 0 package file(s)` for the same files in a scratch git repository, so the fixture of the tasks is a plain directory.
- `renovate/base.json:191-196` already turns off `pinDigests` for the `uses-with` dependency of the github-actions manager for the same reason, which the issue cites.
- `renovate/README.md:10` holds the row of `k8s.json` with the sentence that names the three managers, and `openspec/specs/renovate-image-pins/spec.md:9-10` holds the requirement that the delta modifies; `openspec list --specs` shows `renovate-image-pins` with two requirements, and no active change modifies it.
- `tests/test-renovate-presets.sh:1-6` states that no case compares a setting to its value, and `:291-305` holds the case that keeps `pinDigests` on `kubernetes` on a tagged dependency only, which rule A satisfies (the case passes on the two rules).
- `.github/workflows/ci.yml:198-213` runs `tests/test-renovate-presets.sh` in the job `Repository checks`, so the script is the check of the preset that CI runs.

## Existing Tool Considered

Renovate (https://github.com/renovatebot/renovate, AGPL-3.0, maintained, last activity 2026-12-07) is the tool that reads the preset, and the alternatives check of 2026-12-07 in the issue records the verdict `in-use`. Its package rules cover the whole need: `matchDatasources` and `matchJsonata` select the `kustomize.images` entry, and `pinDigests` is set per rule. The change builds no code, so the build cost is zero, and it deletes no internal code.

## Dependencies

None.
