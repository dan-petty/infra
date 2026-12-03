## ADDED Requirements

### Requirement: Pause of automated sync holds
The ApplicationSet `service-workloads` SHALL list `/spec/syncPolicy/automated/enabled` together with `/spec/source/kustomize/images` in the `jsonPointers` of its `ignoreApplicationDifferences`, so a pause of automated sync of a generated Application stays until a person turns it on again.

#### Scenario: Rendered ignore list holds the pause pointer
- **WHEN** a person runs `kustomize build k8s/bases/service-repos | yq 'select(.metadata.name == "service-workloads").spec.ignoreApplicationDifferences[].jsonPointers[]'`
- **THEN** the output lists `/spec/source/kustomize/images` and `/spec/syncPolicy/automated/enabled`, and the command exits 0

#### Scenario: Pause holds on the cluster
- **WHEN** after the infra release that holds this change, the bump of the `?ref=` of the consumer and the Argo CD sync, a person sets `spec.syncPolicy.automated.enabled: false` on a generated Application of `service-workloads`, waits past the reconcile interval of the ApplicationSet, and runs `kubectl -n argocd get application <name> -o jsonpath='{.spec.syncPolicy.automated.enabled}'`
- **THEN** the command shows `false`, and the value changes only when a person sets the field back to `true`
