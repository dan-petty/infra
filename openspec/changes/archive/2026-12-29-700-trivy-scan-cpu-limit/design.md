# Design: #700

## Context

`helm/trivy-operator/values.yaml:28-36` configures `trivy` scanner settings without specifying `trivy.resources`.

## Decisions

- Set `trivy.resources.limits.cpu: "2"` while preserving the chart default `requests.cpu: 100m`, `requests.memory: 100M`, and `limits.memory: 500M`.

## Rejected alternatives

- **Leave scan Job CPU limit unset in the shared template and override in every consumer**: rejected because every consumer using `helm/trivy-operator/values.yaml` inherits the `500m` bottleneck when scanning large images.
