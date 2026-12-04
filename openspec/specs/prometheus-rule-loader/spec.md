# prometheus-rule-loader Specification

## Purpose

The Prometheus values template loads the alert and recording rules that a consumer gives as labelled ConfigMaps, with no manual step.

## Requirements

### Requirement: A rule file change reloads Prometheus
The values template `helm/prometheus/values.yaml` SHALL make the sidecar `rule-loader` send `POST /-/reload` to Prometheus after it changes a rule file.

#### Scenario: A new rule ConfigMap
- **WHEN** a consumer adds a ConfigMap with the label `prometheus-rule: "true"` and a key that ends in `.yml`.
- **THEN** a live check shows that `prometheus_config_last_reload_success_timestamp_seconds` increases and that `/api/v1/rules` names the rules of the key, with no manual step.

### Requirement: The dynamic rule folder loads a rule file that ends in .yaml
The values template `helm/prometheus/values.yaml` SHALL list the pattern `/etc/prometheus/rules/services/dynamic/*.yaml` in `serverFiles.prometheus.yml.rule_files`, and SHALL keep the patterns `/etc/prometheus/rules/services/base/*.yml` and `/etc/prometheus/rules/services/dynamic/*.yml`.

#### Scenario: The rendered configuration lists the dynamic YAML glob
- **WHEN** An agent runs the K8s run check of `README.md` with the input HELM_CHARTS set to the test chart of the prometheus folder, and that check runs `helm lint`, `helm template` and `helm unittest` on the values template under the dependency name prometheus.
- **THEN** The check exits 0, and the rendered Prometheus configuration lists the pattern `/etc/prometheus/rules/services/dynamic/*.yaml` under `rule_files`.

#### Scenario: The rendered configuration keeps the YML globs
- **WHEN** An agent runs the K8s run check of `README.md` with the input HELM_CHARTS set to the test chart of the prometheus folder, and that check runs `helm lint`, `helm template` and `helm unittest` on the values template.
- **THEN** The check exits 0, and the rendered Prometheus configuration keeps the patterns `/etc/prometheus/rules/services/base/*.yml` and `/etc/prometheus/rules/services/dynamic/*.yml` under `rule_files`.

### Requirement: The sidecar image names its digest
The values template `helm/prometheus/values.yaml` SHALL name the image of the sidecar `rule-loader` by a tag and the `sha256` digest of that tag.

#### Scenario: The render of the test chart
- **WHEN** `helm template` renders the test chart of `helm/prometheus` with the values template.
- **THEN** The validator command shows the image of the sidecar `rule-loader` as `<tag>@sha256:<digest>`.

### Requirement: The sidecar memory limit holds the peak with room
The values template `helm/prometheus/values.yaml` SHALL give the sidecar `rule-loader` a memory limit of at least double the peak of its last OOM kill, 106 MiB, and a memory request of at least 64Mi. The limit comes down only after a period with no OOM kill, in a separate change.

#### Scenario: The render of the test chart
- **WHEN** an agent renders the test chart of `helm/prometheus` with the values template, and reads the resources of the container `rule-loader` of the Deployment with `yq`.
- **THEN** the limit is at least 212Mi and the request is at least 64Mi.
