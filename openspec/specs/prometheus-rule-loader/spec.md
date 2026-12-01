# prometheus-rule-loader Specification

## Purpose

The Prometheus values template loads the alert and recording rules that a consumer gives as labelled ConfigMaps, with no manual step.

## Requirements

### Requirement: A rule file change reloads Prometheus
The values template `helm/prometheus/values.yaml` SHALL make the sidecar `rule-loader` send `POST /-/reload` to Prometheus after it changes a rule file.

#### Scenario: A new rule ConfigMap
- **WHEN** a consumer adds a ConfigMap with the label `prometheus-rule: "true"` and a key that ends in `.yml`.
- **THEN** a live check shows that `prometheus_config_last_reload_success_timestamp_seconds` increases and that `/api/v1/rules` names the rules of the key, with no manual step.
