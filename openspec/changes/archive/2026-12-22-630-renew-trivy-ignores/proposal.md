# Proposal

## Why

Three CRITICAL upstream chart judgments for External Secrets Operator in `helm/.trivyignore.yaml` (`#12`) expired on `2026-12-22`, causing `K8s run / Validate` to fail on open Renovate PRs `#624` and `#625`. Four CloudNativePG judgments (`#18`) expire the next day (`2026-12-23`).

## What Changes

- Renew the 3 External Secrets Operator entries (`KSV-0041` controller, `KSV-0041` cert-controller, `KSV-0114` cert-controller; `#12`) in `helm/.trivyignore.yaml` to `2027-01-21` per owner decision of `2026-12-22`.
- Renew the 4 CloudNativePG entries (`KSV-0041`, `KSV-0053`, `KSV-0056`, `KSV-0114`; `#18`) in `helm/.trivyignore.yaml` to `2027-01-21` per owner decision of `2026-12-22`.
- Leave all other entries in `helm/.trivyignore.yaml` unchanged.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- `helm/.trivyignore.yaml` only.
