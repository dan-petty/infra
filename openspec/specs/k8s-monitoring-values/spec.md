# k8s-monitoring-values Specification

## Purpose

The values template helm/k8s-monitoring/values.yaml of the Grafana k8s-monitoring chart keeps the kube-state-metrics series that measure the containers of a pod, such as the container start time that a runner Job needs.

## Requirements

### Requirement: The kube-state-metrics allowlist keeps the container start series
The kube-state-metrics `includeMetrics` list of `helm/k8s-monitoring/values.yaml` SHALL hold `kube_pod_container_state_started`, so the alloy-metrics collector keeps that series from its kube-state-metrics scrape and Prometheus stores one series for each running or terminated container of a pod, with the container start time as its value.

#### Scenario: The rendered Alloy configuration keeps the container start series
- **WHEN** I run `R="$(mktemp -d)"; RENDERED="$R" KUSTOMIZE_ROOTS= HELM_CHARTS=helm/k8s-monitoring/test-chart PROMTOOL_RULES= TRIVY_IGNORE_FILE=helm/.trivyignore.yaml KUBE_LINTER_IGNORE_FILE=helm/.kubelinterignore.yaml ../github-workflows/scripts/k8s-validate.sh all && grep -rl kube_pod_container_state_started "$R"` on the branch of the change
- **THEN** The command exits with status 0, its output holds `helm lint and helm template helm/k8s-monitoring/test-chart`, and the grep names one file of the folder, the rendered ConfigMap k8s-monitoring-alloy-metrics, and no Deployment file

### Requirement: The kube-state-metrics allowlist keeps the endpoint address and Service type series
The kube-state-metrics `includeMetrics` list of `helm/k8s-monitoring/values.yaml` SHALL hold `kube_endpoint_address` and `kube_service_spec_type`, so the alloy-metrics collector keeps these series from its kube-state-metrics scrape. Prometheus then stores one `kube_endpoint_address` series for each address of an Endpoints object, with the label `ready`, and one `kube_service_spec_type` series for each Service, with the label `type`.

#### Scenario: The rendered Alloy configuration keeps the endpoint address and Service type series
- **WHEN** I run `R="$(mktemp -d)"; RENDERED="$R" KUSTOMIZE_ROOTS= HELM_CHARTS=helm/k8s-monitoring/test-chart PROMTOOL_RULES= TRIVY_IGNORE_FILE=helm/.trivyignore.yaml KUBE_LINTER_IGNORE_FILE=helm/.kubelinterignore.yaml ../github-workflows/scripts/k8s-validate.sh all && grep -rl kube_endpoint_address "$R" && grep -rl kube_service_spec_type "$R"` on the branch of the change
- **THEN** The command exits with status 0, and each grep names one file of the folder, the rendered ConfigMap k8s-monitoring-alloy-metrics, and no Deployment file

### Requirement: The header of the values template names no chart version
The header of `helm/k8s-monitoring/values.yaml` SHALL name the chart `grafana/k8s-monitoring` and SHALL hold no chart version. The dependency pin in `helm/k8s-monitoring/test-chart/Chart.yaml` is the only place of the chart version, so a Renovate update of the pin leaves no stale copy.

#### Scenario: The header holds no chart version and the pin stays
- **WHEN** I run `sed -n 2p helm/k8s-monitoring/values.yaml; grep -n 'version: 4.6.2' helm/k8s-monitoring/test-chart/Chart.yaml` on the branch of the change
- **THEN** The first line printed is `# Chart: grafana/k8s-monitoring` with no version in parentheses, and the grep prints the line of the pin

### Requirement: The kube-state-metrics allowlist keeps the pod label series
The kube-state-metrics `includeMetrics` list of `helm/k8s-monitoring/values.yaml` SHALL hold `kube_pod_labels`, so the alloy-metrics collector keeps that series from its kube-state-metrics scrape and Prometheus stores one series for each pod, with the pod labels as labels of the series.

#### Scenario: The rendered Alloy configuration keeps the pod label series
- **WHEN** I run `R="$(mktemp -d)"; RENDERED="$R" KUSTOMIZE_ROOTS= HELM_CHARTS=helm/k8s-monitoring/test-chart PROMTOOL_RULES= TRIVY_IGNORE_FILE=helm/.trivyignore.yaml KUBE_LINTER_IGNORE_FILE=helm/.kubelinterignore.yaml ../github-workflows/scripts/k8s-validate.sh all && grep -rl kube_pod_labels "$R"` on the branch of the change
- **THEN** The command exits with status 0, its output holds `helm lint and helm template helm/k8s-monitoring/test-chart`, and the grep names one file of the rendered folder, the ConfigMap `k8s-monitoring-alloy-metrics`, and no Deployment file
