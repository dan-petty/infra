# Tasks

## 1. Add the endpoint address and Service type series to the kube-state-metrics allowlist

Kind: manifests. Reads: `helm/k8s-monitoring/values.yaml`, `helm/k8s-monitoring/test-chart/Chart.yaml`, `helm/README.md`. Changes: `helm/k8s-monitoring/values.yaml`.

- [x] 1.1 Add `kube_endpoint_address` after `kube_endpoint_info` and `kube_service_spec_type` after `kube_service_info` in the includeMetrics list of clusterMetrics.kube-state-metrics. Change no other line of the file.
  - Verification: run from the repository root, with `../github-workflows` at the tag of the pin of `ci.yml`: `R="$(mktemp -d)"; RENDERED="$R" KUSTOMIZE_ROOTS= HELM_CHARTS=helm/k8s-monitoring/test-chart PROMTOOL_RULES= TRIVY_IGNORE_FILE=helm/.trivyignore.yaml KUBE_LINTER_IGNORE_FILE=helm/.kubelinterignore.yaml ../github-workflows/scripts/k8s-validate.sh all && grep -rl kube_endpoint_address "$R" && grep -rl kube_service_spec_type "$R"`. It exits with status 0 and each grep names the file `1-helm-k8s-monitoring/default/ConfigMap-k8s-monitoring-alloy-metrics.yaml`.

## Workflow follow-up

- Pending a person: the series reaches a cluster only through an infra release that holds this change and a later move of the pinned infra tag of the consumer. After Argo CD syncs the new release and the alloy-metrics collector scrapes kube-state-metrics, run `devops prometheus query 'kube_endpoint_address{ready="true"}'`. It returns one series for each address of an Endpoints object that has a ready address. Run `devops prometheus query 'kube_service_spec_type'`. It returns one series for each Service. Then dan-petty/homelab can add the alert `KubeServiceNoReadyEndpoint` (dan-petty/homelab#698).
