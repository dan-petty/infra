## RENAMED Requirements

- FROM: `### Requirement: SearXNG and Crawl4AI bases have no hardcoded namespace`
- TO: `### Requirement: The SearXNG base has no hardcoded namespace`

## MODIFIED Requirements

### Requirement: The SearXNG base has no hardcoded namespace
The base `k8s/bases/searxng/` SHALL omit `metadata.namespace`, SHALL declare single-type NetworkPolicies, and SHALL pin third-party images by tag and digest under `images:` in its `kustomization.yaml`.

#### Scenario: Test overlays build and pass static Kubernetes validation
- **WHEN** `kustomize build` renders `k8s/tests/searxng` and `k8s/tests/searxng-monitoring` through `kubeconform -strict`, `kube-linter lint`, and `trivy config --exit-code 1 --severity HIGH,CRITICAL`
- **THEN** all checks exit 0 with zero schema errors, linter findings, or HIGH/CRITICAL misconfigurations
- **AND** `.github/workflows/ci.yml` includes `k8s/tests/searxng` and `k8s/tests/searxng-monitoring` in `kustomize-roots`.

## REMOVED Requirements

### Requirement: The Crawl4AI base skips the stale SBOM file in Trivy scans
**Reason**: The folder `k8s/bases/crawl4ai/` and the overlay `k8s/tests/crawl4ai/` do not exist in infra (#477).
**Migration**: None.
