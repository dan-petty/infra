# Tasks

## 1. Add the Trivy skip-files annotation to Deployment crawl4ai

Kind: other. Reads: `k8s/bases/crawl4ai/deployment.yaml`, `k8s/bases/crawl4ai/kustomization.yaml`, `k8s/tests/crawl4ai/kustomization.yaml`, `mise.toml`, `README.md`. Changes: `k8s/bases/crawl4ai/deployment.yaml`.

- [ ] 1.1 Add the annotation key `trivy-operator.aquasecurity.github.io/skip-files` to the metadata annotations of Deployment `crawl4ai` in `k8s/bases/crawl4ai/deployment.yaml`, above the kept annotation `ignore-check.kube-linter.io/no-rolling-update-strategy`, and change nothing else in that file. Set the value to tmp/project/sbom/sbom.cdx.json, the relative path of the stale SBOM file inside the container image, with no leading slash, and run this check by hand: 1. Run `mise install --locked` from the repository root, which needs a network. 2. Run `out=$(mktemp -d)` and `mise exec -- kustomize build k8s/tests/crawl4ai -o "$out"`: it exits 0 and writes one file for each rendered object. 3. Run `mise exec -- kubeconform -strict -summary "$out"`: it exits 0 with no schema error. 4. Run `mise exec -- kube-linter lint "$out"`: it exits 0 and reports no `no-rolling-update-strategy` finding. 5. Run `mise exec -- trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile helm/.trivyignore.yaml "$out"`: it exits 0. 6. Run `grep -rn 'trivy-operator.aquasecurity.github.io/skip-files' "$out"`: it names one file, the rendered Deployment `crawl4ai`, with the value tmp/project/sbom/sbom.cdx.json, and `grep -rn 'ignore-check.kube-linter.io/no-rolling-update-strategy' "$out"` names the same file.

## 2. Document the skip annotation and the report read in the crawl4ai README

Kind: other. Reads: `k8s/bases/crawl4ai/README.md`, `k8s/bases/crawl4ai/deployment.yaml`. Changes: `k8s/bases/crawl4ai/README.md`.

- [ ] 2.1 Add a short section to `k8s/bases/crawl4ai/README.md`, after the input table, that names the annotation `trivy-operator.aquasecurity.github.io/skip-files`, the image-internal value that the Deployment sets for it, the stale SBOM file of the image that names crawl4ai 0.7.8, the false findings that Trivy Operator reports without the annotation, and the read that a person does after the sync and the next scan: the VulnerabilityReport of Deployment crawl4ai lists no finding for crawl4ai 0.7.8 and still lists the finding of PyJWT 2.10.1
  - Verification: `$ uv run devops ci docs` passes
- [ ] 2.2 Edit `k8s/bases/crawl4ai/README.md` to document the skip-files annotation, the stale SBOM file and the person's read of the VulnerabilityReport
  - Verification: `$ uv run devops ci docs` passes
