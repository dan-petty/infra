## ADDED Requirements

### Requirement: The kube-state-metrics allowlist keeps the pod label series
The kube-state-metrics `includeMetrics` list of `helm/k8s-monitoring/values.yaml` SHALL hold `kube_pod_labels`, so the alloy-metrics collector keeps that series from its kube-state-metrics scrape and Prometheus stores one series for each pod, with the pod labels as labels of the series.

#### Scenario: The rendered Alloy configuration keeps the pod label series
- **WHEN** I run `R="$(mktemp -d)"; RENDERED="$R" KUSTOMIZE_ROOTS= HELM_CHARTS=helm/k8s-monitoring/test-chart PROMTOOL_RULES= TRIVY_IGNORE_FILE=helm/.trivyignore.yaml KUBE_LINTER_IGNORE_FILE=helm/.kubelinterignore.yaml ../github-workflows/scripts/k8s-validate.sh all && grep -rl kube_pod_labels "$R"` on the branch of the change
- **THEN** The command exits with status 0, its output holds `helm lint and helm template helm/k8s-monitoring/test-chart`, and the grep names one file of the rendered folder, the ConfigMap `k8s-monitoring-alloy-metrics`, and no Deployment file
