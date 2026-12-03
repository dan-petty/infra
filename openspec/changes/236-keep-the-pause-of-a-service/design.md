# Design

## Decisions

- **Add `/spec/syncPolicy/automated/enabled` to the `jsonPointers` of `ignoreApplicationDifferences` of `service-workloads`.**: The base already uses `jsonPointers` for the image field at `k8s/bases/service-repos/applicationsets.yaml:106:- /spec/source/kustomize/images`, and a pause changes one boolean, so `prune` and `selfHeal` stay under the control of the template.
- **Keep the item and use argoproj/argo-cd.**: The base already runs that controller, and the controller holds a field only when the base names it in `ignoreApplicationDifferences`, so the base still adds the pointer, the check and the documentation.
- **Assert the whole `jsonPointers` list of `service-workloads` in `tests/test-service-repos.sh`.**: The case at `tests/test-service-repos.sh:278:[.spec.ignoreApplicationDifferences[].jsonPointers[]] | any_c(. == strenv(WRITTEN))` uses `any_c`, so it passes with one pointer; an equality case fails when the pause pointer goes.
- **Keep both groups `other` and prove each group with a `process`.**: The repository holds no `src` directory, and `kustomize`, `helm` and `yq` are not in the image tools of the runner, so the base check runs on a workstation only.
- **Prove the documentation edit of group 2 with the manual check of its `process`, and not with a command.**: The repository holds no `pyproject.toml` and no `uv.lock`, so `uv run devops ci docs` fails before it runs, and no check job of `README.md` reads `docs/service-repos.md`.
- **Prove the pointer and the pause with live check commands in the spec scenarios.**: The scenarios name `kubectl kustomize k8s/bases/service-repos` and `kubectl -n argocd get application <name>`, so each scenario names a command and no test file of the repository.
- **Add the pause rule to the `service-workloads` bullet of `docs/service-repos.md`.**: That bullet at `docs/service-repos.md:42:Updater writes the digest of each image into this field, and the ApplicationSet does not write` already records `ignoreApplicationDifferences`, so a reader finds both rules in one place.

## Rejected alternatives

- **Adopt argoproj/argo-cd and drop the item.**: The controller holds the field only when the base names it; the staged base holds the one pointer `k8s/bases/service-repos/applicationsets.yaml:106:- /spec/source/kustomize/images`, so the check and the documentation still need the change.
- **Ignore the whole `/spec/syncPolicy/automated` block with `jqPathExpressions`.**: The template writes `k8s/bases/service-repos/applicationsets.yaml:127:prune: true` and `k8s/bases/service-repos/applicationsets.yaml:128:selfHeal: true`, so the wider ignore hides drift of both fields.
- **Patch the pause in the overlay of each consumer.**: `docs/service-repos.md:134:## Consumer patches` shows that each consumer builds the base at a release tag, so every consumer repeats the patch, and the issue asks the base to hold the pause for every environment.
- **Write a behavior group and a Python test for the pointer.**: `list_files` of the repository root listed no `src` directory, and `kustomize`, `helm` and `yq` are not in the image tools of the runner, so the plan extends `tests/test-service-repos.sh` and proves it with a manual check.
- **Verify the documentation edit with `uv run devops ci docs`.**: The repository holds no `pyproject.toml` and no `uv.lock`, and `README.md:156:The repository pins no tool. Each called workflow runs in the devtools image of`, so the command fails before it runs.
- **Name `tests/test-service-repos.sh` in a spec scenario as the proof of the pointer.**: `kustomize`, `helm` and `yq` of that script are not in the image tools of the runner, so the command runs on a workstation only; the scenario names the live check `kubectl kustomize k8s/bases/service-repos` instead.

## Security

The change adds one JSON pointer to `ignoreApplicationDifferences` of `service-workloads`, so Argo CD keeps the field `spec.syncPolicy.automated.enabled` of a generated Application as it is. It crosses no trust boundary: it grants no permission, creates no resource, adds no network path and sets no Secret value. It loosens no guard, because Argo CD still reconciles `prune` and `selfHeal` from the template of the set. A person must confirm on the cluster that the pause holds and that a template change to `prune` or `selfHeal` still reaches the Application. The new case of `tests/test-service-repos.sh` fails when the `jsonPointers` list of `service-workloads` holds a member other than the image digest field and the automated-sync pause.
