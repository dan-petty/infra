# Proposal: renew the GCP-0057 judgment to 2027-02-02

## Why

The judgment `GCP-0057` in `tf/.trivyignore.yaml` expires on 2027-01-02 (#251). Then the `trivy config` step of the job `OpenTofu` fails on `tf/examples/gcp`, so `CI gate` fails. The 14 days of the rule for a finding with no released fix ended on 2026-12-06, so a renewal needs a decision of the owner.

## What Changes

- Set `expired_at: 2027-02-02` for `GCP-0057`. The owner decided this date on 2026-12-30.
- Date the comment and the statement of the entry. The entry keeps #251 as its tracking issue.
- The change edits a CI ignore file only, so it has no spec delta. It fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

The job `OpenTofu` passes until 2027-02-02. #251 stays open and tracks the removal of the entry.

## Feasibility

On 2026-12-30:

- The newest release of `aquasecurity/trivy` is `v0.77.0` (2026-12-01).
- The newest version of `terraform-google-modules/kubernetes-engine/google` is `47.2.0` (2026-12-18), which `tf/modules/gcp-gke/main.tf` pins.
- The scan of `tf/examples/gcp` with the entry expired reports only `GCP-0057` and exits 1. With the new date, the scan exits 0.

## Existing Tool Considered

The expiry field of the Trivy ignore file, in use. The change builds nothing and deletes no code.
