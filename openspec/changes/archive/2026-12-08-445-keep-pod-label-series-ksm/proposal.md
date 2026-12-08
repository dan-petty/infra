# Proposal: #445

## Why

The `alloy-metrics` collector drops `kube_pod_labels` because `helm/k8s-monitoring/values.yaml` enables `metricsTuning.useDefaultAllowList` (default `true`) and neither the chart default allowlist nor `metricsTuning.includeMetrics` includes `kube_pod_labels` (#445). `kube-state-metrics` already exports pod labels (`pods=[*]` in `metricLabelsAllowlist`), and the roadmap dashboard of `dan-petty/devops-cli#8374` reads `kube_pod_labels` to show running roadmap row pods by row and repository.

## What Changes

- Add `kube_pod_labels` to `clusterMetrics.kube-state-metrics.metricsTuning.includeMetrics` in `helm/k8s-monitoring/values.yaml`, following #355 and #394.
- Add the requirement `The kube-state-metrics allowlist keeps the pod label series` and its scenario to `openspec/specs/k8s-monitoring-values/spec.md` via this change's spec delta.
- Add no argument to the `kube-state-metrics` Deployment and add no unit test to `test-chart` (per #355, #394, and `openspec/config.yaml`, config-value tests are avoided in favor of the shared K8s validation render).
- Rejected: `kube_job_labels`, because Argo Workflow pods have no Job. Rejected: disabling `useDefaultAllowList`, which would keep every series and inflate cardinality.
- This change modifies the rendered Alloy scrape config observed by Prometheus, so it includes a spec delta (`skip_specs: false`) and fits in one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `k8s-monitoring-values`: Require `kube_pod_labels` in `includeMetrics`.

## Impact

- Values template: `helm/k8s-monitoring/values.yaml`.
- Specs: `openspec/specs/k8s-monitoring-values/spec.md`.
- Cluster after release: Prometheus stores `kube_pod_labels` for each pod, enabling `count(kube_pod_labels{namespace="devops"}) > 0`.

## Feasibility

- `helm/k8s-monitoring/values.yaml` line 187 already sets `metricLabelsAllowlist` with `pods=[*]`, so `kube-state-metrics` exports `kube_pod_labels` with no Deployment flag change.
- Rendering `helm/k8s-monitoring/test-chart` with `helm template` before the edit returns 0 matches for `kube_pod_labels`; after the edit, `helm lint --strict`, `helm template`, and `helm unittest` pass and `kube_pod_labels` appears only in the rendered ConfigMap `k8s-monitoring-alloy-metrics`.

## Existing Tool Considered

`kube-state-metrics` (Apache-2.0, maintained, verdict `in-use` in #445), already deployed by `k8s-monitoring`, exports `kube_pod_labels` and `metricsTuning.includeMetrics` keeps it. No custom code is written; no internal code is deleted.
