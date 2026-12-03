## ADDED Requirements

### Requirement: The header of the values template names no chart version
The header of `helm/k8s-monitoring/values.yaml` SHALL name the chart `grafana/k8s-monitoring` and SHALL hold no chart version. The dependency pin in `helm/k8s-monitoring/test-chart/Chart.yaml` is the only place of the chart version, so a Renovate update of the pin leaves no stale copy.

#### Scenario: The header holds no chart version and the pin stays
- **WHEN** I run `sed -n 2p helm/k8s-monitoring/values.yaml; grep -n 'version: 4.6.2' helm/k8s-monitoring/test-chart/Chart.yaml` on the branch of the change
- **THEN** The first line printed is `# Chart: grafana/k8s-monitoring` with no version in parentheses, and the grep prints the line of the pin
