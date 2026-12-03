# Design

## Decisions

- **Drop the version from the header.** The pin in `helm/k8s-monitoring/test-chart/Chart.yaml` is the one source of truth, and Renovate updates it. A header with no version cannot go stale.
- **Change this file only.** The same defect is in other `helm/*/values.yaml` headers. The pull request body lists them, and each needs its own decision.
- **Prove the header with one search.** The scenario of the requirement runs a search of line 2 of the file. It reads the comment and no value of the configuration.

## Rejected alternatives

- **Set the header to 4.6.2.** The next Renovate update of the pin makes the header stale again.
- **Add a check that compares the header with the pin.** The comment carries no information that a check needs, so removing the comment is simpler than a new check.
