## ADDED Requirements

### Requirement: The sidecar image names its digest
The values template `helm/prometheus/values.yaml` SHALL name the image of the sidecar `rule-loader` by a tag and the `sha256` digest of that tag.

#### Scenario: The render of the test chart
- **WHEN** `helm template` renders the test chart of `helm/prometheus` with the values template.
- **THEN** The validator command shows the image of the sidecar `rule-loader` as `<tag>@sha256:<digest>`.
