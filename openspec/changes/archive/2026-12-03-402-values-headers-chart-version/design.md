# Design

## Decisions

- **Drop the version from each header.** The pin in `helm/<chart>/test-chart/Chart.yaml` is the one source of truth, and Renovate updates it. A header with no version cannot go stale.
- **Keep the chart name.** The name does not go stale, and the reader uses it. This is the form of #396.
- **Prove the headers with one search.** The scenario of the requirement searches line 2 of the files. It reads the comment and no value of the configuration.

## Rejected alternatives

- **Update each header to the pin.** The next Renovate update of a pin makes the header stale again.
- **Add a check that compares each header with its pin.** The comment carries no information that a check needs, so removing the version is simpler than a new check.
