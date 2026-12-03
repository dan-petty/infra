## ADDED Requirements

### Requirement: The kube-state-metrics allowlist keeps the endpoint address and Service type series
The kube-state-metrics `includeMetrics` list of `helm/k8s-monitoring/values.yaml` SHALL hold `kube_endpoint_address` and `kube_service_spec_type`, so the alloy-metrics collector keeps these series from its kube-state-metrics scrape. Prometheus then stores one `kube_endpoint_address` series for each address of an Endpoints object, with the label `ready`, and one `kube_service_spec_type` series for each Service, with the label `type`.

#### Scenario: The rendered Alloy configuration keeps the endpoint address and Service type series
- **WHEN** I run `R="$(mktemp -d)"; RENDERED="$R" KUSTOMIZE_ROOTS= HELM_CHARTS=helm/k8s-monitoring/test-chart PROMTOOL_RULES= TRIVY_IGNORE_FILE=helm/.trivyignore.yaml KUBE_LINTER_IGNORE_FILE=helm/.kubelinterignore.yaml ../github-workflows/scripts/k8s-validate.sh all && grep -rl kube_endpoint_address "$R" && grep -rl kube_service_spec_type "$R"` on the branch of the change
- **THEN** The command exits with status 0, and each grep names one file of the folder, the rendered ConfigMap k8s-monitoring-alloy-metrics, and no Deployment file
