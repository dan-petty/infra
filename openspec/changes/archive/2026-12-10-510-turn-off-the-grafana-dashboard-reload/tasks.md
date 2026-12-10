# Tasks

## 1. The trivy step passes on the grafana render

Kind: other (a values template). The trivy step of the K8s run is the test: it fails before the change and passes after it.

- [x] 1.1 Reproduce KSV-0109 on the ConfigMap `grafana-sidecar-reload` with the reload of the dashboard sidecar on
  - Verification: `$ D=$(mktemp -d) && helm template grafana grafana --repo https://grafana-community.github.io/helm-charts -f helm/grafana/values.yaml --set sidecar.dashboards.skipReload=false > "$D/grafana.yaml" && (cd "$D" && trivy config --exit-code 1 --severity HIGH,CRITICAL .)` exits 1 with `KSV-0109 (HIGH): ConfigMap 'grafana-sidecar-reload'`.
- [x] 1.2 Set `sidecar.dashboards.skipReload: true` in `helm/grafana/values.yaml`, with a comment that gives the reason
  - Verification: `$ HELM_CHARTS=helm/grafana/test-chart TRIVY_IGNORE_FILE=helm/.trivyignore.yaml ../github-workflows/scripts/k8s-validate.sh render trivy` exits 0 and resolves the chart `grafana` 15.0.0 or later.
- [x] 1.3 Check that no judgment admits a finding of the grafana render
  - Verification: `$ D=$(mktemp -d) && helm template grafana grafana --repo https://grafana-community.github.io/helm-charts -f helm/grafana/values.yaml > "$D/grafana.yaml" && (cd "$D" && trivy config --exit-code 1 --severity HIGH,CRITICAL .)` exits 0 with no ignore file, and `git diff --exit-code origin/main -- helm/.trivyignore.yaml` exits 0.

## 2. The documents name the setting

Kind: other (documents).

- [x] 2.1 Name the dashboard sidecar with no reload request in the row of `grafana` in `helm/README.md`
  - Verification: `$ grep -n 'sends no reload request' helm/README.md` prints the row of `grafana`.

## 3. The checks of the changed files pass

Kind: other (checks).

- [x] 3.1 Run the K8s run, the lint and the private-data guard of the changed files
  - Verification: `$ KUSTOMIZE_ROOTS="$(ls -d k8s/tests/*/)" HELM_CHARTS="$(yq -r '.jobs["k8s-validate"].with["helm-charts"]' .github/workflows/ci.yml)" PROMTOOL_RULES=k8s/components/example/rules/example.rules.yaml TRIVY_IGNORE_FILE=helm/.trivyignore.yaml ../github-workflows/scripts/k8s-validate.sh all && yamllint --strict helm/grafana/values.yaml && scripts/private-data-scan.sh dir .` exits 0.
- [x] 3.2 Validate the OpenSpec change
  - Verification: `$ devops openspec validate --all --strict` exits 0.

## Workflow follow-up

- Pending a person: merge the pull request of this item in `dan-petty/infra`.
- Pending an agent: after the merge, check that `K8s run / Validate` of the next pull request of `dan-petty/infra` passes.
- Pending an agent: after the merge, rebase dan-petty/infra#509 on `main` and check that its `K8s run / Validate` passes.
