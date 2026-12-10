# grafana-values Specification

## Purpose

The values template of Grafana loads the dashboards of the sidecar with the file provider of Grafana, and the trivy step of the K8s run passes on its render.

## Requirements

### Requirement: The dashboard sidecar sends no reload request
The values template `helm/grafana/values.yaml` SHALL set `sidecar.dashboards.skipReload: true`, so the render holds no ConfigMap `grafana-sidecar-reload` and no admin credentials in the sidecar container.

#### Scenario: The trivy step passes on the grafana render
- **WHEN** `scripts/k8s-validate.sh render trivy` of dan-petty/github-workflows runs on `helm/grafana/test-chart` with the latest upstream chart `grafana` and `TRIVY_IGNORE_FILE=helm/.trivyignore.yaml`.
- **THEN** The validator command exits 0, and the render holds no file `ConfigMap-grafana-sidecar-reload.yaml`.

#### Scenario: No judgment admits a finding of the grafana render
- **WHEN** The validator command `trivy config --exit-code 1 --severity HIGH,CRITICAL` runs on the grafana render with no ignore file.
- **THEN** The validator command exits 0.
