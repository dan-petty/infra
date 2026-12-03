# Proposal

## Why

A pause of automated sync of a generated Application comes back within about 30 seconds: the ApplicationSet `service-workloads` of `k8s/bases/service-repos` writes each Application back from its template, and its `ignoreApplicationDifferences` covers only `/spec/source/kustomize/images` (#236).

## What Changes

- Add `/spec/syncPolicy/automated/enabled` under the `jsonPointers` of `ignoreApplicationDifferences` of `service-workloads` in `k8s/bases/service-repos/applicationsets.yaml`.
- Add the case `service-workloads: the ignore list keeps the image digest field and the automated-sync pause` to `tests/test-service-repos.sh`, so the whole `jsonPointers` list is asserted and not one member of it.
- State in the `service-workloads` bullet of `docs/service-repos.md` that the pause holds until a person turns automated sync on again.
- The change carries a spec delta: the base is a manifest, and a consumer observes the new pointer and the pause rule.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `service-repos`: The ignore list keeps the automated-sync pause, A pause of automated sync holds until a person turns it on

## Impact

- Code: `k8s/bases/service-repos/applicationsets.yaml`
- Documents: `docs/service-repos.md`
- Tests: `tests/test-service-repos.sh`

## Feasibility

- The probes say, word for word: The path `docs/service-repos.md` is a file of the staging commit. The path `tests/test-service-repos.sh` is a file of the staging commit.
- The probes say, word for word: The path `spec.syncPolicy.automated.enabled` is no file of the staging commit. No commit in the history deleted or renamed it. The probes say the same of `spec.ignoreApplicationDifferences` and `ignoreApplicationDifferences.jsonPointers`, so those names are fields of a generated Application and no path that a commit removed.
- The probes left `k8s/bases/service-repos/applicationsets.yaml` unprobed: they say, word for word, Not probed, the bound of 10 commands is reached.
- `read_file` of `k8s/bases/service-repos/applicationsets.yaml` lines 95 to 140 confirmed the premise of the issue: it showed `k8s/bases/service-repos/applicationsets.yaml:104:ignoreApplicationDifferences:` with the one pointer `k8s/bases/service-repos/applicationsets.yaml:106:- /spec/source/kustomize/images`.
- The same read showed the template sync policy of `service-workloads`: `k8s/bases/service-repos/applicationsets.yaml:127:prune: true` and `k8s/bases/service-repos/applicationsets.yaml:128:selfHeal: true`, so `spec.syncPolicy.automated.enabled` is the one field of the sync policy that a person sets and the template does not write.
- `read_file` of `tests/test-service-repos.sh` lines 262 to 285 showed the one ignore-list case at `tests/test-service-repos.sh:278:[.spec.ignoreApplicationDifferences[].jsonPointers[]] | any_c(. == strenv(WRITTEN))`; its `any_c` passes with one pointer, so the change adds a case that compares the whole list.
- `read_file` of `docs/service-repos.md` lines 30 to 50 showed the bullet that the change extends: `docs/service-repos.md:42:Updater writes the digest of each image into this field, and the ApplicationSet does not write`, so the bullet names only the image pointer.
- `references` for `ignoreApplicationDifferences` answered `References to 'ignoreApplicationDifferences': files 5, lines 5.`: `tests/test-service-repos.sh` line 278, `docs/service-repos.md` line 41, `k8s/bases/service-repos/applicationsets.yaml` line 104, and two files under `openspec/changes/archive/`. The three staged files are the changes of group 1 and group 2, so each file of the answer outside the archive is covered.
- `read_file` of `k8s/bases/service-repos/kustomization.yaml` showed `k8s/bases/service-repos/kustomization.yaml:8:- applicationsets.yaml`, so `kubectl kustomize k8s/bases/service-repos` renders the ApplicationSet that the change touches.
- The set is the `jsonPointers` of `ignoreApplicationDifferences` of `service-workloads`. The staged tree holds one member, `/spec/source/kustomize/images` at `k8s/bases/service-repos/applicationsets.yaml:106:- /spec/source/kustomize/images`; the change keeps it, because Image Updater writes that field, and adds `/spec/syncPolicy/automated/enabled`, because a person pauses automated sync with it. The new case asserts the whole list of two members, so a third member fails the case.
- The review finding is the reason of this fix and no defect of the new plan: the command of the rejected plan cannot run. `list_files` of the repository root answered `.devops .github .gitignore .gitleaks.toml .pre-commit-config.yaml .release-please-manifest.json .tflint.hcl .yamllint.yaml AGENTS.md CHANGELOG.md CLAUDE.md GEMINI.md LICENSE README.md ansible charts docs github helm k8s openspec release-please-config.json renovate scripts tests tf version.txt`, with no `pyproject.toml`, no `uv.lock` and no `src`, and `read_file` of `README.md` showed `README.md:156:The repository pins no tool. Each called workflow runs in the devtools image of`.
- `uv run devops ci docs` cannot run: the repository holds no `pyproject.toml` and no `uv.lock`, so the command fails before it reads a file. `read_file` of `README.md` lines 163 to 187 showed the table of the check jobs, and no row of that table names a command that reads `docs/service-repos.md`.
- A negative search of the `! git grep` form cannot prove the new sentence of the bullet either, because the literal `ignoreApplicationDifferences` stays in the bullet. Group 2 therefore proves the documentation edit with the manual check of its `process`.
- `list_files` of the repository root showed no `mise.toml`, and `read_file` of `.pre-commit-config.yaml` showed `.pre-commit-config.yaml:18:entry: scripts/private-data-scan.sh git --pre-commit --staged` with no `mise exec`, so the manual check of group 1 runs `tests/test-service-repos.sh` with the tools of the devtools image on `PATH` (README.md, "Tools") and runs no `mise` command.
- Runner capability of group 1: the manual check runs `tests/test-service-repos.sh`, which needs `kustomize`, `helm` and `yq`; the context lists `kustomize` and `helm` as `NOT_IN_RUNNER`, and `yq` is in neither the image tools nor the excluded list of the context, so the script is `NOT_IN_RUNNER` too. `kubeconform` of the script is in the image tools, and `kubectl kustomize` needs only `kubectl`, which is in the image tools. The pod has a read-only root, no cluster token and no container engine. The failure class of the group is `test`.
- Group 2 introduces no command and no verify program: it changes `docs/service-repos.md`, and its `process` is a person reading the bullet, so the group names no program, no failure class and no runner capability.
- The plan calls no function of a program, so no call of the plan needs a checkout of the repository, a client of a service or a network.
- The plan relies on no constant of the staged tree, so `constant_claims` is empty.
- The first checks against the real system are `kubectl kustomize k8s/bases/service-repos` and `tests/test-service-repos.sh`, run from the repository root in a shell that holds the tools of the devtools image on `PATH`. After the release that holds the change and the bump of the `?ref=` of the consumer, the live check is `kubectl -n argocd get application <name> -o jsonpath='{.spec.syncPolicy.automated.enabled}'`.
- `read_issue` for #366 answered `#366 pull request, closed: fix(k8s): force-update the images of a service` and `The pull request merged.`, so the sequencing that comment 5 of the issue asks for is done and `dependencies` is empty.

## Existing Tool Considered

argoproj/argo-cd (https://github.com/argoproj/argo-cd), Apache-2.0, maintained, last activity 2026-11-28: its ApplicationSet controller holds the fields that `ignoreApplicationDifferences.jsonPointers` names, and the base already runs that controller, so the change builds no code and adds one pointer, one case and one sentence.

## Dependencies

None.
