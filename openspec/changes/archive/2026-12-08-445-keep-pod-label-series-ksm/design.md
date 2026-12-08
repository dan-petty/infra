# Design

## Decisions

- **Add `kube_pod_labels` to `clusterMetrics.kube-state-metrics.metricsTuning.includeMetrics`**: Follows the established pattern of #355 (`kube_pod_container_state_started`) and #394 (`kube_endpoint_address`, `kube_service_spec_type`), keeping `useDefaultAllowList` enabled.
- **Verify through `helm lint --strict`, `helm template`, and `helm unittest`**: Matches `openspec/config.yaml` and #394, confirming the rendered ConfigMap `k8s-monitoring-alloy-metrics` keeps `kube_pod_labels` while no Deployment changes.

## Rejected alternatives

- **Use `kube_job_labels`**: Rejected because Argo Workflow pods have no Job, missing workflow row pods.
- **Set `metricsTuning.useDefaultAllowList: false`**: Rejected because keeping every `kube-state-metrics` metric unnecessarily increases Prometheus series cardinality.
- **Add a Helm unit test asserting the raw YAML list**: Rejected per #355, #394, and `openspec/config.yaml`, which specify rendered K8s validation as the scenario proof.
