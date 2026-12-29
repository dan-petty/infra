# trivy-operator-values Specification

## Purpose

Define the shared Helm values defaults for Trivy Operator vulnerability scan Job resources so consumers avoid severe CFS CPU throttling when scanning large container images.

## Requirements

### Requirement: Scan Job CPU Limit Default
`helm/trivy-operator/values.yaml` SHALL set `trivy.resources.limits.cpu` to `"2"` while keeping `requests.cpu` at `100m`, `requests.memory` at `100M`, and `limits.memory` at `500M`.

#### Scenario: Helm template renders 2-CPU scan Job limit
- **WHEN** `helm/trivy-operator/values.yaml` is linted and rendered with the `trivy-operator` test chart
- **THEN** `trivy-operator-trivy-config` sets `trivy.resources.limits.cpu` to `"2"` and `yamllint --strict` exits 0
