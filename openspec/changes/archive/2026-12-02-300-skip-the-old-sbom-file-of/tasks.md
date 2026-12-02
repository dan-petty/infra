# Tasks

## 1. Add the Trivy skip-files annotation to Deployment crawl4ai

Kind: other. Reads: `k8s/bases/crawl4ai/deployment.yaml`, `k8s/bases/crawl4ai/kustomization.yaml`, `k8s/tests/crawl4ai/kustomization.yaml`, `README.md`. Changes: `k8s/bases/crawl4ai/deployment.yaml`.

- [x] 1.1 Add the annotation key `trivy-operator.aquasecurity.github.io/skip-files` to the metadata annotations of Deployment `crawl4ai` in `k8s/bases/crawl4ai/deployment.yaml`, with the value tmp/project/sbom/sbom.cdx.json, the path of the stale SBOM file inside the container image, and keep the annotation `ignore-check.kube-linter.io/no-rolling-update-strategy`
  - Verification: `$ out=$(mktemp -d) && kustomize build k8s/tests/crawl4ai -o "$out" && grep -rn 'skip-files' "$out"` names the rendered Deployment `crawl4ai` with the value tmp/project/sbom/sbom.cdx.json
  - Verification: `$ kubeconform -strict -summary "$out" && kube-linter lint "$out" && trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile helm/.trivyignore.yaml "$out"` exits 0

## 2. Document the skip annotation and the report read in the crawl4ai README

Kind: other. Reads: `k8s/bases/crawl4ai/README.md`, `k8s/bases/crawl4ai/deployment.yaml`. Changes: `k8s/bases/crawl4ai/README.md`.

- [x] 2.1 Add a short section to `k8s/bases/crawl4ai/README.md`, after the input table, that names the annotation, the stale SBOM file of the image, the false findings that Trivy Operator reports without the annotation, and the read that a person does after the sync and the next scan: the VulnerabilityReport of Deployment crawl4ai lists no finding for crawl4ai 0.7.8 and still lists the finding of PyJWT 2.10.1
  - Verification: `$ scripts/private-data-scan.sh dir .` exits 0
