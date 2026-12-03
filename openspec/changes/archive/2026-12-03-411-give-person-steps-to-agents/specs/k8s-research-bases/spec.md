## MODIFIED Requirements

### Requirement: The Crawl4AI base skips the stale SBOM file in Trivy scans
The base `k8s/bases/crawl4ai/` SHALL set the annotation `trivy-operator.aquasecurity.github.io/skip-files` to tmp/project/sbom/sbom.cdx.json on Deployment `crawl4ai` of `k8s/bases/crawl4ai/deployment.yaml`, and SHALL keep the annotation `ignore-check.kube-linter.io/no-rolling-update-strategy`.

#### Scenario: The render holds both annotations and passes the checks
- **WHEN** an agent renders `k8s/tests/crawl4ai` with `kustomize build` and runs `kubeconform -strict`, `kube-linter lint` and `trivy config --exit-code 1 --severity HIGH,CRITICAL` on the result
- **THEN** each check exits 0, and the rendered Deployment `crawl4ai` holds the annotation `trivy-operator.aquasecurity.github.io/skip-files` with the value tmp/project/sbom/sbom.cdx.json and the annotation `ignore-check.kube-linter.io/no-rolling-update-strategy`

#### Scenario: The consumer report drops the stale findings
- **WHEN** after the sync an agent runs `kubectl -n research get vulnerabilityreports.aquasecurity.github.io -o yaml`
- **THEN** the report lists no finding for `crawl4ai` 0.7.8 and still lists the finding of `PyJWT` 2.10.1
