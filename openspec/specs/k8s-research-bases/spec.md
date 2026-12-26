# k8s-research-bases Specification

## Purpose

The Kustomize base, the test overlays and the CI validation of the SearXNG metasearch engine under `k8s/bases/`.

## Requirements

### Requirement: The SearXNG base has no hardcoded namespace
The base `k8s/bases/searxng/` SHALL omit `metadata.namespace`, SHALL declare single-type NetworkPolicies, and SHALL pin third-party images by tag and digest under `images:` in its `kustomization.yaml`.

#### Scenario: Test overlays build and pass static Kubernetes validation
- **WHEN** `kustomize build` renders `k8s/tests/searxng` and `k8s/tests/searxng-monitoring` through `kubeconform -strict`, `kube-linter lint`, and `trivy config --exit-code 1 --severity HIGH,CRITICAL`
- **THEN** all checks exit 0 with zero schema errors, linter findings, or HIGH/CRITICAL misconfigurations
- **AND** `.github/workflows/ci.yml` includes `k8s/tests/searxng` and `k8s/tests/searxng-monitoring` in `kustomize-roots`.

### Requirement: SearXNG settings are parameterized and monitoring is an optional component
`k8s/bases/searxng/` SHALL generate `searxng-settings` from `settings.yml` via `configMapGenerator` (`outgoing.useragent_suffix: https://example.com`) so overlays override it with `behavior: merge`, and `k8s/components/searxng-monitoring/` SHALL provide the optional `ServiceMonitor` and `searxng-monitoring-ingress` NetworkPolicy.

#### Scenario: Monitoring component and settings merge override render cleanly
- **WHEN** `kustomize build` renders `k8s/tests/searxng-monitoring`
- **THEN** the rendered output includes `ServiceMonitor`, `searxng-monitoring-ingress`, and the merged `useragent_suffix` without altering `k8s/tests/searxng`
