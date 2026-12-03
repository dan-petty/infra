# Proposal: #387

## Why

Prometheus holds no series of the addresses of a Service endpoint and no series of the type of a Service (#387). The kube-state-metrics scrape tuning of the k8s-monitoring values template keeps `kube_endpoint_info` and `kube_service_info`, but not the two families that show how many addresses an endpoint has and what type a Service has. So no alert rule can tell that a Service has no ready endpoint (dan-petty/homelab#698). The change adds the two names to the tuning list.

## What Changes

- Add `kube_endpoint_address` to the kube-state-metrics `includeMetrics` list of `helm/k8s-monitoring/values.yaml`, directly after `kube_endpoint_info`.
- Add `kube_service_spec_type` to the same list, directly after `kube_service_info`.
- Add one requirement to the capability `k8s-monitoring-values`.
- Add no `kube_endpoint_address_available` and no `kube_endpoint_address_not_ready`. These families do not exist in the kube-state-metrics version of the chart (see Feasibility).
- Add no unit test to the test chart. See the rejected alternative in the design.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `k8s-monitoring-values`: The kube-state-metrics allowlist keeps the endpoint address and the Service type series

## Impact

- Code: `helm/k8s-monitoring/values.yaml`

## Feasibility

- The test chart pins k8s-monitoring 4.6.2. `helm template` of that chart with the values template renders the image `registry.k8s.io/kube-state-metrics/kube-state-metrics:v2.20.0`.
- The kube-state-metrics docs at the tag v2.20.0 (`docs/metrics/service/endpoint-metrics.md`) list `kube_endpoint_address` as STABLE, with the labels `endpoint`, `namespace`, `ip`, `port_name`, `port_protocol`, `port_number` and `ready`. The page lists no `kube_endpoint_address_available` and no `kube_endpoint_address_not_ready`, so those families are not in this version. The only deprecation on the page is `kube_endpoint_ports`.
- The docs at the same tag (`docs/metrics/service/service-metrics.md`) list `kube_service_spec_type` as STABLE, with the labels `service`, `namespace`, `uid` and `type`.
- The rendered kube-state-metrics Deployment has the argument `--resources=...,services,...,endpoints`, so both collectors run. The values template adds `endpoints` with `telemetryServices.kube-state-metrics.collectorsExtra`, and the chart default has `services`. The Deployment has no metric allowlist argument, so the scrape keep rule of the collector is the only filter.
- Before the change, the rendered ConfigMap `k8s-monitoring-alloy-metrics` has `kube_endpoint_info` and `kube_service_info` and neither new name. After the change, the keep rule of `prometheus.relabel "kube_state_metrics"` holds `kube_endpoint_info|kube_endpoint_address` and `kube_service_info|kube_service_spec_type`.
- The check `k8s-validate.sh all` of `dan-petty/github-workflows` exits with status 0 on the branch: lint, kubeconform, kube-linter, trivy and helm unittest pass.

## Existing Tool Considered

kubernetes/kube-state-metrics (Apache-2.0, maintained) is the exporter that the k8s-monitoring chart already deploys. The change accepts two of its series through the includeMetrics tuning and builds no code. It deletes no internal code.

## Dependencies

None.
