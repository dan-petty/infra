# Proposal: #700

## Why

`helm/trivy-operator/values.yaml` does not set `trivy.resources.limits.cpu`, so vulnerability scan Job pods inherit the upstream chart default of `500m` (#700). Scanning multi-gigabyte container images throttles scan pods on 92 % to 99.7 % of CFS periods (88.2 ms mean wait per 100 ms period), slowing vulnerability scans and risking timeouts.

## What Changes

- Set `trivy.resources` (`requests: {cpu: 100m, memory: 100M}`, `limits: {cpu: "2", memory: 500M}`) in `helm/trivy-operator/values.yaml`.

The change fits one pull request.

## Capabilities

### New Capabilities
- `trivy-operator-values`: default Trivy Operator scan Job CPU/memory resource bounds.

### Modified Capabilities
None.

## Impact

- Raises the default scan Job CPU limit from `500m` to `2` without changing CPU requests (`100m`).
- Consumers that pin the next release tag inherit the updated default unless overridden.
- Rollback reverts `helm/trivy-operator/values.yaml`.

## Feasibility

**Premise verdict:** holds

- Upstream Trivy Operator chart `0.39.0` renders `trivy.resources` into `ConfigMap/trivy-operator-trivy-config` (`trivy.resources.limits.cpu: 500m` by default).
- Measured scan pod throttling across multi-GB images was `92.3%`–`99.7%` with `88.2 ms` mean wait/period (`50 ms + 88.2 ms = 138.2 ms < 200 ms`).

## Existing Tool Considered

The upstream `trivy-operator` Helm chart's native `trivy.resources` configuration covers the need. No custom code is added or removed.
