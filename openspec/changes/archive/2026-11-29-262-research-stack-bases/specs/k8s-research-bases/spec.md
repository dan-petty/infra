# k8s-research-bases Specification

## Purpose

Shared Kubernetes Kustomize bases, test overlays, CI validation, and Renovate rules for the SearXNG metasearch engine and the Crawl4AI page fetcher under `k8s/bases/`.

## ADDED Requirements

### Requirement: SearXNG and Crawl4AI bases have no hardcoded namespace
The bases `k8s/bases/searxng/` and `k8s/bases/crawl4ai/` SHALL omit `metadata.namespace`, SHALL declare single-type NetworkPolicies, and SHALL pin third-party images by tag and digest under `images:` in each `kustomization.yaml`.

#### Scenario: Test overlays build and pass static Kubernetes validation
- **WHEN** `kustomize build` renders `k8s/tests/searxng` and `k8s/tests/crawl4ai` through `kubeconform -strict`, `kube-linter lint`, and `trivy config --exit-code 1 --severity HIGH,CRITICAL`
- **THEN** all checks exit 0 with zero schema errors, linter findings, or HIGH/CRITICAL misconfigurations
- **AND** `.github/workflows/ci.yml` includes `k8s/tests/searxng` and `k8s/tests/crawl4ai` in `kustomize-roots`.
