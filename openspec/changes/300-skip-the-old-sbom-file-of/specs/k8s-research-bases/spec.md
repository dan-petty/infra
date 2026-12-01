## ADDED Requirements

### Requirement: The Crawl4AI base skips the stale SBOM file in Trivy scans
The base `k8s/bases/crawl4ai/` SHALL set the annotation `trivy-operator.aquasecurity.github.io/skip-files` to tmp/project/sbom/sbom.cdx.json on Deployment `crawl4ai` of `k8s/bases/crawl4ai/deployment.yaml`, and SHALL keep the annotation `ignore-check.kube-linter.io/no-rolling-update-strategy`.

#### Scenario: The k8s check accepts the Deployment
- **WHEN** a person runs `uv run devops ci --check --only k8s` after the change
- **THEN** the check exits 0, and the render of `k8s/bases/crawl4ai/deployment.yaml` holds the annotation `trivy-operator.aquasecurity.github.io/skip-files` with the value tmp/project/sbom/sbom.cdx.json

#### Scenario: The kube-linter exception stays
- **WHEN** a person runs `uv run devops ci --check --only k8s` after the change
- **THEN** the check exits 0 and reports no `no-rolling-update-strategy` finding for Deployment `crawl4ai` of `k8s/bases/crawl4ai/deployment.yaml`

#### Scenario: The consumer report drops the stale findings
- **WHEN** after the sync a person runs `kubectl -n research get vulnerabilityreports.aquasecurity.github.io -o yaml`
- **THEN** the report lists no finding for `crawl4ai` 0.7.8 and still lists the finding of `PyJWT` 2.10.1
