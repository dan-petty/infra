## ADDED Requirements

### Requirement: The title of a Docker Hub image update names the full image
`renovate/base.json` SHALL give the topic of the full image name, with no `Docker tag` and no `Docker digest` words, to an image of Docker Hub (a name with no registry host), so that the summary of a tag update stays within 60 characters. The rule MUST NOT match an image with a registry host.

#### Scenario: A long Docker Hub image name
- **WHEN** `tests/test-renovate-presets.sh` runs
- **THEN** the case of the Docker Hub image passes: for `otel/opentelemetry-collector-contrib`, the last rule that sets a topic has no `Docker` word, and the summary `update otel/opentelemetry-collector-contrib to v0.166.0` has at most 60 characters

#### Scenario: An image with a registry host
- **WHEN** `tests/test-renovate-presets.sh` runs
- **THEN** the case of the registry-host image passes: the last rule that sets a topic for `ghcr.io/cloudnative-pg/postgresql` keeps the two-part name and the words `Docker tag`
