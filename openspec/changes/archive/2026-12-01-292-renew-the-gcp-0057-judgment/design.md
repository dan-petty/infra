# Design

## Decisions

- Renew `GCP-0057` for 3 days under the rule for a finding with no released fix: a narrow entry, a tracking issue (#251) and new evidence.

## Rejected alternatives

- Remove the entry or move a version: no newer release of Trivy or of the module exists, and the scan still reports the finding.
- A longer date: the rule allows steps of 3 days, and 14 days in all.
