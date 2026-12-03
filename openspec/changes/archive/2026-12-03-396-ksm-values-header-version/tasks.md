# Tasks

## 1. Drop the chart version from the header of the values template

Kind: docs. Reads: `helm/k8s-monitoring/values.yaml`, `helm/k8s-monitoring/test-chart/Chart.yaml`. Changes: `helm/k8s-monitoring/values.yaml`.

- [x] 1.1 Change line 2 of `helm/k8s-monitoring/values.yaml` to `# Chart: grafana/k8s-monitoring`. Change no other line of the file.
  - Verification: run from the repository root: `sed -n 2p helm/k8s-monitoring/values.yaml`. It prints `# Chart: grafana/k8s-monitoring`, and `grep -n 'version: 4.6.2' helm/k8s-monitoring/test-chart/Chart.yaml` prints one line.
