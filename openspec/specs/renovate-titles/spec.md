# renovate-titles Specification

## Purpose

The titles that the shared Renovate preset `renovate/base.json` gives the update pull requests, so that they pass the title check.

## Requirements

### Requirement: The title of an image update names the image in short form
`renovate/base.json` SHALL name an image with a registry host by the last two parts of its reference in the title of an update, and SHALL leave the current tag out of the title of a digest update.

#### Scenario: A long image reference
- **WHEN** Renovate opens an update of `ghcr.io/dan-petty/devops-cli/service` to `v0.221.15`
- **THEN** the live check `Semantic PR title` passes with the title `chore(deps): update devops-cli/service Docker tag to v0.221.15`

### Requirement: The title of an infra pin names dan-petty/infra
`renovate/base.json` SHALL give the topic `dan-petty/infra` to each form of the name of this repository (`dan-petty/infra`, `github.com/dan-petty/infra`, `https://github.com/dan-petty/infra`, `https://github.com/dan-petty/infra.git`).

#### Scenario: Each form of the name
- **WHEN** `tests/test-renovate-presets.sh` runs
- **THEN** the case of the infra name passes: for each form, the last rule that sets a topic and can match the form has a topic that starts with `dan-petty/infra`

### Requirement: The title of a pin of dan-petty/github-workflows names the repository
`renovate/base.json` SHALL give the topic `dan-petty/github-workflows` to each form of the name of dan-petty/github-workflows (`dan-petty/github-workflows`, `github.com/dan-petty/github-workflows`, `https://github.com/dan-petty/github-workflows`, `https://github.com/dan-petty/github-workflows.git`), and the topic `dan-petty/github-workflows template` to its copier template.

#### Scenario: Each form of the name
- **WHEN** `tests/test-renovate-presets.sh` runs
- **THEN** the case of the name dan-petty/github-workflows passes: for each form, the last rule that sets a topic and can match the form has a topic that starts with `dan-petty/github-workflows`

#### Scenario: The copier update
- **WHEN** `tests/test-renovate-presets.sh` runs
- **THEN** the case passes that the last rule that sets a topic and can match the copier update of `https://github.com/dan-petty/github-workflows.git` gives the topic `dan-petty/github-workflows template`

### Requirement: The title of a Docker Hub image update names the full image
`renovate/base.json` SHALL give the topic of the full image name, with no `Docker tag` and no `Docker digest` words, to an image of Docker Hub (a name with no registry host), so that the summary of a tag update stays within 60 characters. The rule MUST NOT match an image with a registry host.

#### Scenario: A long Docker Hub image name
- **WHEN** `tests/test-renovate-presets.sh` runs
- **THEN** the case of the Docker Hub image passes: for `otel/opentelemetry-collector-contrib`, the last rule that sets a topic has no `Docker` word, and the summary `update otel/opentelemetry-collector-contrib to v0.166.0` has at most 60 characters

#### Scenario: An image with a registry host
- **WHEN** `tests/test-renovate-presets.sh` runs
- **THEN** the case of the registry-host image passes: the last rule that sets a topic for `ghcr.io/cloudnative-pg/postgresql` keeps the two-part name and the words `Docker tag`
