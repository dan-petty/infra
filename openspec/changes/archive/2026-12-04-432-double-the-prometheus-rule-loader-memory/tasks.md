# Tasks

## 1. Double the memory of the rule-loader sidecar

Kind: manifest. Reads: `helm/prometheus/values.yaml`. Changes: `helm/prometheus/values.yaml`.

- [x] 1.1 Set `limits.memory` to 256Mi and `requests.memory` to 64Mi in the resources of the sidecar `rule-loader`. Change no other line.
  - Verification: run from the repository root: `git diff -U0 origin/main -- helm/prometheus/values.yaml | grep -E '^[+-][^+-]'` prints the two memory lines of the sidecar and no other line.
- [x] 1.2 Run the K8s run check on the test chart of the prometheus folder.
  - Verification: run `HELM_CHARTS=helm/prometheus/test-chart TRIVY_IGNORE_FILE=helm/.trivyignore.yaml scripts/k8s-validate.sh all` of the pinned dan-petty/github-workflows. It exits 0.
