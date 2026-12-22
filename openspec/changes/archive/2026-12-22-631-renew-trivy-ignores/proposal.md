# Proposal

## Why

Twenty upstream chart judgments in `helm/.trivyignore.yaml` expire on `2026-12-23`, which would break `K8s run / Validate` on `main` and open pull requests the next day.

## What Changes

- Renew all 20 entries in `helm/.trivyignore.yaml` expiring on `2026-12-23` for 30 days to `2027-01-21` per owner decision of `2026-12-22`:
  - Barman Cloud (`#18`, 1 entry)
  - Argo Workflows (`#18`, 2 entries)
  - Traefik (`#16`, 1 entry)
  - cert-manager (`#16`, 3 entries)
  - k8s-monitoring (`#78`, 4 entries)
  - Argo CD (`#19`, 5 entries)
  - Mattermost operator (`#56`, 4 entries)
- Preserve each entry's `id`, `paths`, severity label, and tracking issue reference.
- Leave all other 33 entries in `helm/.trivyignore.yaml` unchanged.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- `helm/.trivyignore.yaml` only.
