# otel-ingest

Single-type kube-router NetworkPolicies, ResourceQuota, and LimitRange for the isolated `otel-ingest` namespace (devops-cli ADR 0064). Pair with `helm/otel-collector/values.yaml` and `helm/otel-collector/values-ingest.yaml`.

## Consumers

- `dan-petty/homelab` (`otel-ingest`, `dan-petty/homelab#1225`) at a release tag.
