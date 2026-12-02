# k8s-research-bases Specification

## Purpose

Shared Kubernetes Kustomize bases, test overlays, CI validation, and Renovate rules for the SearXNG metasearch engine and the Crawl4AI page fetcher under `k8s/bases/`.

## Requirements

### Requirement: SearXNG and Crawl4AI bases have no hardcoded namespace
The bases `k8s/bases/searxng/` and `k8s/bases/crawl4ai/` SHALL omit `metadata.namespace`, SHALL declare single-type NetworkPolicies, and SHALL pin third-party images by tag and digest under `images:` in each `kustomization.yaml`.

#### Scenario: Test overlays build and pass static Kubernetes validation
- **WHEN** `kustomize build` renders `k8s/tests/searxng`, `k8s/tests/searxng-monitoring`, and `k8s/tests/crawl4ai` through `kubeconform -strict`, `kube-linter lint`, and `trivy config --exit-code 1 --severity HIGH,CRITICAL`
- **THEN** all checks exit 0 with zero schema errors, linter findings, or HIGH/CRITICAL misconfigurations
- **AND** `.github/workflows/ci.yml` includes `k8s/tests/searxng`, `k8s/tests/searxng-monitoring`, and `k8s/tests/crawl4ai` in `kustomize-roots`.

### Requirement: SearXNG settings are parameterized and monitoring is an optional component
`k8s/bases/searxng/` SHALL generate `searxng-settings` from `settings.yml` via `configMapGenerator` (`outgoing.useragent_suffix: https://example.com`) so overlays override it with `behavior: merge`, and `k8s/components/searxng-monitoring/` SHALL provide the optional `ServiceMonitor` and `searxng-monitoring-ingress` NetworkPolicy.

#### Scenario: Monitoring component and settings merge override render cleanly
- **WHEN** `kustomize build` renders `k8s/tests/searxng-monitoring`
- **THEN** the rendered output includes `ServiceMonitor`, `searxng-monitoring-ingress`, and the merged `useragent_suffix` without altering `k8s/tests/searxng`

### Requirement: The Crawl4AI base skips the stale SBOM file in Trivy scans
The base `k8s/bases/crawl4ai/` SHALL set the annotation `trivy-operator.aquasecurity.github.io/skip-files` to tmp/project/sbom/sbom.cdx.json on Deployment `crawl4ai` of `k8s/bases/crawl4ai/deployment.yaml`, and SHALL keep the annotation `ignore-check.kube-linter.io/no-rolling-update-strategy`.

#### Scenario: The render holds both annotations and passes the checks
- **WHEN** a person renders `k8s/tests/crawl4ai` with `kustomize build` and runs `kubeconform -strict`, `kube-linter lint` and `trivy config --exit-code 1 --severity HIGH,CRITICAL` on the result
- **THEN** each check exits 0, and the rendered Deployment `crawl4ai` holds the annotation `trivy-operator.aquasecurity.github.io/skip-files` with the value tmp/project/sbom/sbom.cdx.json and the annotation `ignore-check.kube-linter.io/no-rolling-update-strategy`

#### Scenario: The consumer report drops the stale findings
- **WHEN** after the sync a person runs `kubectl -n research get vulnerabilityreports.aquasecurity.github.io -o yaml`
- **THEN** the report lists no finding for `crawl4ai` 0.7.8 and still lists the finding of `PyJWT` 2.10.1
