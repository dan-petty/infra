## ADDED Requirements

### Requirement: The sidecar memory limit holds the peak with room
The values template `helm/prometheus/values.yaml` SHALL give the sidecar `rule-loader` a memory limit of at least double the peak of its last OOM kill, 106 MiB, and a memory request of at least 64Mi. The limit comes down only after a period with no OOM kill, in a separate change.

#### Scenario: The render of the test chart
- **WHEN** an agent renders the test chart of `helm/prometheus` with the values template, and reads the resources of the container `rule-loader` of the Deployment with `yq`.
- **THEN** the limit is at least 212Mi and the request is at least 64Mi.
