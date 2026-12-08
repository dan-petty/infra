# Design

## Context

`renovate/k8s.json` sets `pinDigests` in one package rule for the managers `kubernetes`, `helm-values` and `argocd` (#408, #422). Renovate merges the extracted dependency into the package file config and applies the package rules to that merged config (`lib/workers/repository/process/fetch.ts:97-101`), so the rule overrides the `pinDigests: false` that `getOciChartDep` sets (`lib/modules/manager/helmv3/oci.ts:47-51`). The `argocd` manager gives four kinds of dependency, and only an entry of `kustomize.images` carries a `replaceString` (proposal.md, Feasibility).

## Goals / Non-Goals

- Goal: the preset plans a `pinDigest` update only for a dependency whose manager can write a digest: a dependency of the `kubernetes` or `helm-values` manager, and the `kustomize.images` entry of the `argocd` manager.
- Goal: `renovate-config-validator --strict renovate/k8s.json` and `tests/test-renovate-presets.sh` keep passing.
- Non-goal: change the `argocd` manager or another manager of Renovate, or add a custom manager or a script.
- Non-goal: add a case to `tests/test-renovate-presets.sh` that reads a rule of the preset (#407).

## Decisions

- **Split the rule into rule A and rule B.** Rule A keeps `matchManagers: ["kubernetes", "helm-values"]`, `matchCurrentValue: "/.+/"` and `pinDigests: true`. Rule B sets `matchManagers: ["argocd"]`, `matchDatasources: ["docker"]`, `matchCurrentValue: "/.+/"`, `matchJsonata: ["$exists(replaceString)"]` and `pinDigests: true`. The `kubernetes` and `helm-values` managers write a digest into the `image:` or values field that holds the tag, so they keep the pin; the `argocd` manager has one dependency that holds a digest and three that do not.
- **Select the one pinnable `argocd` dependency with `matchDatasources: ["docker"]` and `matchJsonata: ["$exists(replaceString)"]`.** An entry of `kustomize.images` is the only `argocd` dependency of the `docker` datasource with a `replaceString` (`lib/modules/manager/argocd/extract.ts:142`, `lib/modules/manager/dockerfile/extract.ts:239-241`); an OCI Helm chart also has the `docker` datasource but no `replaceString` (`lib/modules/manager/helmv3/oci.ts:39-42`), and a git source has `git-tags` and a chart of a Helm repository has `helm`. `matchJsonata` evaluates against the whole merged dependency config (`lib/util/package-rules/jsonata.ts:27`), so `$exists(replaceString)` reads the field that only the `kustomize.images` entry carries.
- **Keep `matchCurrentValue: "/.+/"` in both rules.** The case of `tests/test-renovate-presets.sh:291-305` requires every rule that enables `pinDigests` for `kubernetes` to match a tag and to skip an empty `currentValue`, and an untagged `kustomize.images` entry gets no pin for the same reason.
- **Give each rule a `description` with its reason.** A reader of the preset and the Renovate config validator then see why the `argocd` rule is narrower than the other rule.
- **Prove the result with the Renovate lookup dry run, and add no case to `tests/test-renovate-presets.sh`.** The header of the script (`tests/test-renovate-presets.sh:1-6`) says no case compares a setting to its value, and the issue asks for the dry run as the proof. The script still runs as the check of the preset that CI runs (`.github/workflows/ci.yml:198-213`).
- **Correct the `k8s.json` row of `renovate/README.md` and the requirement of `openspec/specs/renovate-image-pins/spec.md`.** Both name the three managers and one rule, and both would describe a pin that the preset no longer plans. The requirement changes through this change, so the delta holds the whole requirement and its scenarios.

## Rejected alternatives

- **Remove `argocd` from the `pinDigests` rule.** It is simpler, but a `kustomize.images` entry at a tag then gets no digest pin, against the owner decision of dan-petty/devops-cli#8537 (2026-12-04) that Renovate pins the tag and the digest of each devops-cli image in the manifest that owns it, which for an Argo CD Application is `kustomize.images`.
- **Add a later rule that turns off `pinDigests` for the datasources `git-tags` and `helm`.** An OCI Helm chart has the `docker` datasource (`lib/modules/manager/argocd/extract.ts:59-70`), so its pin still fails, which is the second failing branch of the issue.
- **Match on `matchDepTypes` or `matchFileNames` to separate the dependencies of one Application.** All four kinds of dependency come from one file, and the manager sets no `depType` on either the git source or the `kustomize.images` entry, so neither option separates them.
- **Add a `jq` case to `tests/test-renovate-presets.sh` that reads the new rule.** It compares a setting of the preset to its value, which the header of the script excludes (`tests/test-renovate-presets.sh:1-6`) and #407 records.
- **Change the `argocd` manager upstream so that it sets `digestPinningUnsupported`.** The preset turns the pin on and overrides the manager (`fetch.ts:97-101`), so the preset is the source of the problem; an upstream change would also wait for a Renovate release.
- **Match the `kustomize.images` entry with `matchJsonata` only, without `matchDatasources`.** The rule would then rest on `replaceString` alone and would not name the kind of dependency it means: a git source or a chart that gains a `replaceString` in a later Renovate release would get a pin again. The datasource keeps the rule on the `docker` dependency of the `argocd` manager, and `matchJsonata` excludes the one `docker` dependency that has no `replaceString`.

## Risks / Trade-offs

- A later Renovate release renames `replaceString` or stops passing it to `matchJsonata`, and rule B then matches no dependency, so a `kustomize.images` entry loses its pin. The task that runs the dry run names the pin of the entry `nginx`, so a missing pin shows up before the merge; the post-merge check reads the Dependency Dashboard of each consumer.
- A later Renovate release gives an OCI Helm chart a `replaceString`, and rule B then matches it and the pin fails again. The task that runs the dry run stops and comments the output on #458 when the OCI chart gets a pin, and the post-merge check reads the log of the next self-hosted Renovate run.
- The local platform of Renovate 45.16.2 found no repository config in a scratch git repository and read the same files in a plain directory, so the fixture of the tasks is a plain directory. The extracted dependencies are the same, and the dry run reads the same `renovate.json`.

## Open Questions

- Where the self-hosted Renovate run keeps its log is outside this repository, so the post-merge check names the `gh search issues` command of the Dependency Dashboard, which an agent can run from any host, and reads the log of the run in the consumer repository that the dashboard belongs to.
