# Proposal: renew the GCP-0057 judgment to 2026-12-04

## Why

The judgment `GCP-0057` in `tf/.trivyignore.yaml` expired on 2026-12-01 (#292). The `trivy config` step of the job `OpenTofu` fails on `tf/examples/gcp`, so `CI gate` fails.

## What Changes

- Set `expired_at: 2026-12-04` for `GCP-0057`: 3 more days, 12 in all since 2026-11-22, within the limit of 14 days.
- Date the comment of the entry. The entry keeps #251 as its tracking issue.
- The change edits a CI ignore file only, so it has no spec delta. It fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

The job `OpenTofu` passes until 2026-12-04. #251 stays open and tracks the removal of the entry. After 2026-12-06, the owner decides.

## Feasibility

On 2026-12-01:

- The newest release of `aquasecurity/trivy` is `v0.76.2` (2026-11-05), the pinned version.
- The newest release of the GKE module is `v47.0.0` (2026-10-30), the pinned version.
- The scan of `tf/examples/gcp` with the expired entry reports only `GCP-0057`.

## Existing Tool Considered

The expiry field of the Trivy ignore file, in use. The change builds nothing and deletes no code.
