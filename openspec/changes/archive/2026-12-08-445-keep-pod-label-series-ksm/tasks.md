# Tasks

## 1. Data: Keep `kube_pod_labels` in `k8s-monitoring` values template

Kind: data. Reads: `helm/k8s-monitoring/values.yaml`, `openspec/specs/k8s-monitoring-values/spec.md`. Changes: `helm/k8s-monitoring/values.yaml`.

- [x] 1.1 Add `kube_pod_labels` to `clusterMetrics.kube-state-metrics.metricsTuning.includeMetrics` in `helm/k8s-monitoring/values.yaml`.
  - Verification: `$ TMPV=$(mktemp) && yq '{"k8s-monitoring": .}' helm/k8s-monitoring/values.yaml > "$TMPV" && helm template k8s-monitoring helm/k8s-monitoring/test-chart -f "$TMPV" -f helm/k8s-monitoring/test-chart/ci/test-values.yaml | grep -n kube_pod_labels && rm -f "$TMPV"` matches `kube_pod_labels` in the rendered Alloy config only.

## 2. Checks and validation

Kind: other. Reads: `README.md` ("Checks"), `helm/README.md`. Changes: none.

- [x] 2.1 Run `helm lint --strict`, `helm unittest`, `yamllint --strict`, and `scripts/private-data-scan.sh dir .`.
  - Verification: `$ TMPV=$(mktemp) && yq '{"k8s-monitoring": .}' helm/k8s-monitoring/values.yaml > "$TMPV" && helm lint --strict helm/k8s-monitoring/test-chart -f "$TMPV" -f helm/k8s-monitoring/test-chart/ci/test-values.yaml && helm unittest helm/k8s-monitoring/test-chart -f "$TMPV" && rm -f "$TMPV" && yamllint --strict helm/k8s-monitoring/values.yaml && scripts/private-data-scan.sh dir .` exits 0.

## Workflow follow-up

- Pending a person: merge the pull request of this item in `dan-petty/infra`.
- Pending an agent: after an infra release carrying this change reaches the cluster, verify `count(kube_pod_labels{namespace="devops"})` returns a value above 0.
