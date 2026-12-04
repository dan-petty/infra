# Proposal: #432

## Why

The sidecar `rule-loader` of the Prometheus server pod had one OOM kill on 2026-12-01 at about 22:20Z. Its peak memory was 106 MiB of the 128 MiB limit (#432). The owner rule of 2026-12-04 says: on an OOM kill, double the memory allocation until no OOM shows for a reasonable period, and tune unused memory down only after that, in another pull request.

## What Changes

- Raise `limits.memory` of the sidecar `rule-loader` in `helm/prometheus/values.yaml` from 128Mi to 256Mi.
- Raise `requests.memory` of the same sidecar from 32Mi to 64Mi, in proportion to the limit. The nodes have free memory.
- Add one requirement to the capability `prometheus-rule-loader`.
- Change no other line. The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `prometheus-rule-loader`: the sidecar holds a memory limit above its peak

## Impact

- Code: `helm/prometheus/values.yaml` (the resources of the sidecar `rule-loader`)
- Consumers: the next release of infra holds the values. The tag bump is a Renovate pull request in homelab. The Prometheus pod restarts with the new limits after the sync.

## Feasibility

- The live pod showed `requests.memory` 32Mi and `limits.memory` 128Mi (kubectl, 2026-12-04). The file at origin/main held the same values.
- `scripts/k8s-validate.sh all` of dan-petty/github-workflows v0.8.15 with the test chart of `helm/prometheus` exits 0 on the new values.

## Existing Tool Considered

Kubernetes resource limits already do the work. A vertical autoscaler (open, maintained) could set the size, but the owner rule asks for a plain doubling and a later tune-down from evidence. The change builds no code.
