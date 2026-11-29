# Tasks

## 1. Behavior

- [x] 1.1 Create shared `k8s/bases/searxng/` and `k8s/bases/crawl4ai/` bases and test overlays
  - Verification: `$ mise exec -- kustomize build k8s/tests/searxng | kubeconform -strict -summary && mise exec -- kustomize build k8s/tests/crawl4ai | kubeconform -strict -summary`
- [x] 1.2 Add both test overlays to CI `kustomize-roots`, add the SearXNG Renovate rule to `renovate/base.json`, and run `kube-linter`, `trivy`, `yamllint`, and `private-data-scan`
  - Verification: `$ mise exec -- scripts/private-data-scan.sh dir . && mise exec -- tests/test-ci-check-names.sh`

## 2. Documents

- [x] 2.1 Document `searxng` and `crawl4ai` bases in `k8s/bases/README.md` and each base README
  - Verification: `$ mise exec -- yamllint --strict k8s/bases/searxng k8s/bases/crawl4ai`
