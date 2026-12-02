## Purpose

The values template of Argo CD names the Valkey image that the chart renders, so each consumer syncs one immutable image.

## Requirements

### Requirement: The Valkey image names its digest
The values template `helm/argo-cd/values.yaml` SHALL name the Valkey image of `redis.image` by a tag and the `sha256` digest of that tag.

#### Scenario: The render of the test chart
- **WHEN** `helm template` renders the test chart of `helm/argo-cd` with the values template.
- **THEN** The validator command shows the Valkey image as `<tag>@sha256:<digest>`.
