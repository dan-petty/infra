# helm-values-headers Specification

## Purpose

The header of each values template under helm/ names the chart and no chart version, so a Renovate update of the pin of the test chart leaves no stale copy in a comment.

## Requirements

### Requirement: The header of a values template names no chart version
The `# Chart:` line of each `helm/<chart>/values.yaml` header SHALL name the chart and SHALL hold no chart version. The dependency pin in `helm/<chart>/test-chart/Chart.yaml` is the only place of the chart version, so a Renovate update of the pin leaves no stale copy.

#### Scenario: Search the headers for a chart version
- **WHEN** I run `grep -H -n -E '^# Chart: ' helm/*/values.yaml | grep -c '('` on the branch of the change
- **THEN** The command prints `0`, so no `# Chart:` line holds a version in parentheses
