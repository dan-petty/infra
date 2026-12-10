# Design

## Context

The trivy step of `scripts/k8s-validate.sh` (dan-petty/github-workflows v0.12.0) runs `trivy config --exit-code 1 --severity HIGH,CRITICAL` on the render of each test chart. The test chart `helm/grafana/test-chart` takes the latest upstream chart `grafana` (`version: "*"`, `helm/README.md`). The chart 15.0.0 renders the ConfigMap `grafana-sidecar-reload` with the script `files/sidecar-reload.py`. The script reads the admin password from the environment variable `GRAFANA_API_PASSWORD`, and the ConfigMap holds no secret value.

## Sources

- The chart `grafana` 15.0.0 of `https://grafana-community.github.io/helm-charts`:
  - `templates/configmap-sidecar-reload.yaml` renders the ConfigMap only when `grafana.sidecar.reloadScriptEnabled` is true.
  - `templates/_helpers.tpl`, `grafana.sidecar.reloadScriptEnabled`, is true when one of the sidecars `alerts`, `dashboards`, `datasources`, `notifiers` or `plugins` has `enabled: true` and `skipReload: false`.
  - `templates/_helpers.tpl`, `grafana.sidecar.reloadEnv`, gives the sidecar `GRAFANA_API_USERNAME` and `GRAFANA_API_PASSWORD` from the admin Secret only when the reload is on.
  - `values.yaml` sets `sidecar.dashboards.skipReload: false` and `reloadURL: "http://localhost:3000/api/admin/provisioning/dashboards/reload"`.
  - `templates/_config.tpl`, `grafana.configDashboardProviderData`, writes the provider with `updateIntervalSeconds: 30` when the value is not set.
- The trivy rule KSV-0109 (`configMap_with_secrets.rego`, checks bundle of trivy 0.77.0): "Storing secrets in configMaps is unsafe". It matches each data value of a ConfigMap with patterns such as `(?i)(password\s*(=|:))`. The recommended action is "Remove password/secret from configMap data value". The line `PASSWORD = os.environ.get("GRAFANA_API_PASSWORD", "")` of the script matches the pattern.
- `helm/README.md`, "trivy judgments": each entry of `helm/.trivyignore.yaml` names one finding ID on the file of one object, with a reason and an expiry date.
- The SECURITY.md of devops-cli, "A Finding with No Fix": an agent gives an ignore entry an expiry date of 3 days. The agent can renew it to at most 14 days in all.
- Grafana 13.4.0, `pkg/services/provisioning/dashboards/file_reader.go`, `pollChanges`: the file provider reads the dashboard folder again at each `updateIntervalSeconds`.

## Decision

Option (a): set `sidecar.dashboards.skipReload: true` in `helm/grafana/values.yaml`.

The values template turns on only the dashboard sidecar (`sidecar.datasources.enabled: false`, and no other sidecar is on). With `skipReload: true`, `grafana.sidecar.reloadScriptEnabled` is false, so the chart renders no ConfigMap `grafana-sidecar-reload`. KSV-0109 then has no object to report. The values keep each feature that they use:

- The sidecar still writes the dashboard of each ConfigMap with the label `grafana_dashboard`, from all namespaces.
- The sidecar still puts each dashboard in the folder of its annotation `grafana_folder`.
- The provider still has `foldersFromFilesStructure: true`.
- Grafana reads the folder again each 30 seconds (`pollChanges`), so it loads each new, changed or deleted dashboard.

The only change that a user sees is a delay of at most 30 seconds before a changed dashboard appears. The sidecar container also gets no admin credentials, which is least privilege. With the chart 14.x, the sidecar no longer gets `REQ_USERNAME` and `REQ_PASSWORD`. The script of the chart 15.0.0 says that k8s-sidecar sends these values with each request that it makes.

## Rejected alternatives

- **Option (b): a judgment in `helm/.trivyignore.yaml` for KSV-0109 on `*-helm-grafana/*/ConfigMap-grafana-sidecar-reload.yaml`.** Rejected. Option (a) removes the object and keeps each feature that the values use, so no judgment is necessary. A judgment keeps the reload path, which gives the admin credentials to the sidecar container. A judgment also expires: SECURITY.md of devops-cli gives an agent 3 days, and at most 14 days in all. Thus the check fails again after the last renewal, unless the owner names a longer date. The date 2027-01-09 of the refine design is 30 days, which is more than the limit of an agent.
- **Set `sidecar.dashboards.initDashboards: true` with `skipReload: true`.** Rejected. The comment of `values.yaml` of the chart says that this init container loads the dashboards at startup when the reload is off. Grafana reads the folder each 30 seconds, so the dashboards load without it. The init container adds one more container that kube-linter and trivy check.
- **Set `updateIntervalSeconds` to 10 or less.** Rejected. `pollChanges` then uses a file watcher, and falls back to 30 seconds on an error. The default of 30 seconds is sufficient, and the values template keeps the upstream default.

## Risks

- A consumer that turns on another sidecar with `skipReload: false` renders the ConfigMap again. The consumer then sets `skipReload: true` on that sidecar, or adds its own judgment. Only the dashboard provider of Grafana has `updateIntervalSeconds`, so a consumer that turns on another sidecar keeps the reload of that sidecar.
