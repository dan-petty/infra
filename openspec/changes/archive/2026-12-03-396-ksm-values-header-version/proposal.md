# Proposal: #396

## Why

The header of `helm/k8s-monitoring/values.yaml` names the chart version 4.6.1 (#396). The test chart `helm/k8s-monitoring/test-chart/Chart.yaml` pins 4.6.2. A reader of the header gets the wrong version for the render that the checks run. Renovate updates the pin of the test chart only, so a second copy of the version in a comment goes stale at each update.

## What Changes

- Remove the chart version from line 2 of the header of `helm/k8s-monitoring/values.yaml`. The line reads `# Chart: grafana/k8s-monitoring`.
- Add one requirement to the capability `k8s-monitoring-values`.
- Change no other line and no other file. The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `k8s-monitoring-values`: The header of the values template names no chart version

## Impact

- Code: `helm/k8s-monitoring/values.yaml` (one comment line)

## Feasibility

- The pin is `version: 4.6.2` at line 6 of `helm/k8s-monitoring/test-chart/Chart.yaml`, and `Chart.lock` holds the same version. The header held `(4.6.1)`.
- A search of the repository, outside the archive of OpenSpec changes, finds no script, check or document that reads the `# Chart:` header. `helm/README.md` names the chart version 4.6.2 from the pin, not from the header.
- Other headers have the same defect and stay as they are. In `helm/argo-workflows`, `helm/loki`, `helm/otel-collector`, `helm/prometheus` and `helm/traefik`, the version of the header differs from the pin of the test chart. The headers of `helm/cert-manager`, `helm/cloudnative-pg`, `helm/gitea`, `helm/plugin-barman-cloud`, `helm/prometheus-operator-crds` and `helm/tempo` hold the pinned version now, but go stale at the next update.

## Existing Tool Considered

Renovate (open, maintained) already updates the pin of the test chart. It does not update a version in a YAML comment. The change removes the second copy, so Renovate keeps the only one. It builds no code.

## Dependencies

None.
