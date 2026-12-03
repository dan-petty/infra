## ADDED Requirements

### Requirement: The ignore list keeps the automated-sync pause
The ApplicationSet `service-workloads` of `k8s/bases/service-repos` SHALL list `/spec/syncPolicy/automated/enabled` together with `/spec/source/kustomize/images` in the `jsonPointers` of its `ignoreApplicationDifferences`.

#### Scenario: Rendered ignore list holds the pause pointer
- **WHEN** A person runs `kubectl kustomize k8s/bases/service-repos` after the change to `k8s/bases/service-repos/applicationsets.yaml` merges
- **THEN** the rendered ApplicationSet `service-workloads` holds the `jsonPointers` `/spec/source/kustomize/images` and `/spec/syncPolicy/automated/enabled` under `ignoreApplicationDifferences`, and the command exits 0

### Requirement: A pause of automated sync holds until a person turns it on
A pause of automated sync of a generated Application of `service-workloads` MUST stay until a person sets `spec.syncPolicy.automated.enabled` to `true` again.

#### Scenario: Pause of a generated Application on the cluster
- **WHEN** After the release that holds the change to `k8s/bases/service-repos/applicationsets.yaml` and the sync of the consumer, a person sets `spec.syncPolicy.automated.enabled` to `false` on a generated Application and runs `kubectl -n argocd get application <name> -o jsonpath='{.spec.syncPolicy.automated.enabled}'` after the reconcile interval
- **THEN** the command shows `false`, and the pause goes only when a person sets the field to `true` again
