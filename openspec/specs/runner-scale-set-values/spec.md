# runner-scale-set-values Specification

## Purpose

The values template of the upstream chart gha-runner-scale-set: what each consumer gets for the listener and the runner pods.

## Requirements

### Requirement: The listener memory fits its use
The values template SHALL give the listener container a memory request of 52Mi and a memory limit of 148Mi.

#### Scenario: A render of the chart with the values template
- **WHEN** `helm template` renders the upstream chart with `helm/gha-runner-scale-set/values.yaml`
- **THEN** the listener container asks for 52Mi with a limit of 148Mi
