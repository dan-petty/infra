# Tasks

## 1. Add the pause pointer to the base and its check

Kind: other. Reads: `k8s/bases/service-repos/applicationsets.yaml`, `tests/test-service-repos.sh`. Changes: `tests/test-service-repos.sh`, `k8s/bases/service-repos/applicationsets.yaml`.

- [ ] 1.1 First, in `tests/test-service-repos.sh`, add the case `service-workloads: the ignore list keeps the image digest field and the automated-sync pause` after the `FailOnSharedResource` case: call `expect` with that name, the file `$workloads`, the expression `[.spec.ignoreApplicationDifferences[].jsonPointers[]] | sort` and the expected list `["/spec/source/kustomize/images", "/spec/syncPolicy/automated/enabled"]`. That case fails on the staged base, which holds the one pointer at `k8s/bases/service-repos/applicationsets.yaml:106:- /spec/source/kustomize/images`. Then, in `k8s/bases/service-repos/applicationsets.yaml`, add the line `- /spec/syncPolicy/automated/enabled` under the `jsonPointers` of `ignoreApplicationDifferences`, and change the comment above that key to say that a pause writes `spec.syncPolicy.automated.enabled` and that the set writes neither that field nor the image digest back. Run the manual check of `process`, and run this check by hand: 1. In a shell that holds the tools of the devtools image on `PATH` (README.md, "Tools"), run `tests/test-service-repos.sh` from the repository root. 2. Before the change to `k8s/bases/service-repos/applicationsets.yaml`, the new case prints `FAIL`; after the change it prints `ok`. 3. Each other case still prints `ok`, and the last line reports the number of passed cases. 4. Run `kubectl kustomize k8s/bases/service-repos` and read the `jsonPointers` of the ApplicationSet `service-workloads`: the list holds `/spec/source/kustomize/images` and `/spec/syncPolicy/automated/enabled`.

## 2. Document the pause rule of a generated Application

Kind: other. Reads: `docs/service-repos.md`, `k8s/bases/service-repos/applicationsets.yaml`. Changes: `docs/service-repos.md`.

- [ ] 2.1 Extend the `service-workloads` bullet of the section `Settings of the ApplicationSets` in `docs/service-repos.md`: name the pointers `/spec/source/kustomize/images` and `/spec/syncPolicy/automated/enabled`, keep the sentence on the Image Updater write-back, and add that the ApplicationSet does not turn automated sync back on, so a pause holds until a person sets `spec.syncPolicy.automated.enabled` to `true` again. Run the manual check of `process`, and run this check by hand: 1. In a shell that holds the tools of the devtools image on `PATH` (README.md, "Tools"), read the `service-workloads` bullet of the section `Settings of the ApplicationSets` in `docs/service-repos.md`. 2. The bullet names `/spec/source/kustomize/images` and `/spec/syncPolicy/automated/enabled`, and it says that a pause of automated sync holds until a person sets the field to `true` again. 3. Run `tests/test-service-repos.sh` from the repository root and confirm that each case passes.
- [ ] 2.2 Edit `docs/service-repos.md` with the pause pointer and the pause rule
  - Verification: `$ uv run devops ci docs` passes

## Criteria

- Group 1: `kubectl kustomize k8s/bases/service-repos` shows the pointer.
- Group 1: The checks of the repository pass.
