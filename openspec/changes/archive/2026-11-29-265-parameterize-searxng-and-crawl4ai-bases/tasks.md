# Tasks

## 1. Behavior

- [x] 1.1 Convert `k8s/bases/searxng/configmap.yaml` to `settings.yml` with `configMapGenerator` and extract `k8s/components/searxng-monitoring/`
  - Verification: `$ mise exec -- kubeconform -strict` and `$ mise exec -- kube-linter lint` on `kustomize build k8s/tests/searxng`, `k8s/tests/searxng-monitoring`, and `k8s/tests/crawl4ai`
- [x] 1.2 Add `k8s/tests/searxng-monitoring` test overlay to `.github/workflows/ci.yml` (`kustomize-roots`) and run security/lint checks
  - Verification: `$ ./tests/test-ci-check-names.sh && mise exec -- yamllint --strict && ./scripts/private-data-scan.sh dir . && mise exec -- trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile helm/.trivyignore.yaml k8s`

## 2. Documents

- [x] 2.1 Update `k8s/bases/searxng/README.md`, `k8s/bases/crawl4ai/README.md`, and `k8s/components/README.md`
  - Verification: `$ rg -n "searxng-monitoring|configMapGenerator" k8s/`
