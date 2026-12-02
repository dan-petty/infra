# Tasks

## 1. README

- [x] 1.1 Set `HELM_CHARTS` of the `K8s run` row of `README.md` with `yq` from the input `helm-charts` of `ci.yml`, and name `yq` in the section "Tools"
  - Verification: `$ yq -r '.jobs["k8s-validate"].with["helm-charts"]' .github/workflows/ci.yml | grep . | wc -l` prints 18
- [x] 1.2 Run the `K8s run` command of `README.md` with `../github-workflows` at the tag `v0.8.1`
  - Verification: `$ KUSTOMIZE_ROOTS="$(ls -d k8s/tests/*/)" HELM_CHARTS="$(yq -r '.jobs["k8s-validate"].with["helm-charts"]' .github/workflows/ci.yml)" PROMTOOL_RULES=k8s/components/example/rules/example.rules.yaml TRIVY_IGNORE_FILE=helm/.trivyignore.yaml ../github-workflows/scripts/k8s-validate.sh all` exits 0
