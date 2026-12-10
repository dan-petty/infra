# Proposal: #510

## Why

The check `K8s run / Validate` fails on each pull request, so `CI gate` fails (#510). The test chart `helm/grafana/test-chart` floats on the latest upstream chart `grafana`. The chart 15.0.0 adds the ConfigMap `grafana-sidecar-reload` when a sidecar reloads Grafana. The script `sidecar-reload.py` of that ConfigMap holds the line `PASSWORD = os.environ.get("GRAFANA_API_PASSWORD", "")`. The trivy rule KSV-0109 finds the pattern `password =` in the value and reports a HIGH finding.

## What Changes

The values template `helm/grafana/values.yaml` sets `sidecar.dashboards.skipReload: true`. The dashboard sidecar then sends no reload request to Grafana, and the chart renders no ConfigMap `grafana-sidecar-reload`. Grafana reads the dashboard folder again at each `updateIntervalSeconds` of the provider. The chart default of this value is 30 seconds. Thus each dashboard of a labelled ConfigMap still loads in its folder.

The sidecar container also gets no admin credentials. The row of `grafana` in `helm/README.md` names the setting. `helm/.trivyignore.yaml` gets no new entry, and no entry admits another finding. This change fits one pull request.

## Acceptance criteria

- `K8s run / Validate` passes with the latest upstream chart `grafana` (15.0.0 or later).
- The cause is fixed at its source: a values setting of `helm/grafana/values.yaml` that removes the ConfigMap, or a written judgment in `helm/.trivyignore.yaml` for KSV-0109 on this one object, with a reason and an expiry date (`helm/README.md`, "trivy judgments").
- No other finding of the grafana render is admitted.

## Capabilities

### New Capabilities

- `grafana-values`: the Grafana values template loads the dashboards of the sidecar with no reload request, and the trivy step passes on its render.

## Impact

- `helm/grafana/values.yaml`, `helm/README.md`.
- A consumer sees a changed dashboard in Grafana at the next scan, at most 30 seconds later, not at once.
- With the chart 14.x, the dashboard sidecar no longer gets the environment variables `REQ_USERNAME`, `REQ_PASSWORD` and `REQ_URL`. With the chart 15.x, it no longer gets `GRAFANA_API_USERNAME`, `GRAFANA_API_PASSWORD` and the script volume.

## Feasibility

Command output on 2026-12-10, with helm v4.3.3 and trivy 0.77.0, confirmed the premise. `scripts/k8s-validate.sh render trivy` of dan-petty/github-workflows v0.12.0, on `helm/grafana/test-chart` at `main`, resolves `grafana-15.0.0.tgz`. It exits 1 with KSV-0109 on `1-helm-grafana/default/ConfigMap-grafana-sidecar-reload.yaml`. The helper `grafana.sidecar.reloadScriptEnabled` in `templates/_helpers.tpl` of the chart 15.0.0 renders the ConfigMap only when a sidecar has `enabled: true` and `skipReload: false`. The values template turns on only the dashboard sidecar. The function `pollChanges` in `pkg/services/provisioning/dashboards/file_reader.go` of Grafana 13.4.0 reads the dashboard folder again at each `updateIntervalSeconds`.

## Existing Tool Considered

The value `sidecar.dashboards.skipReload` of the upstream chart and the file provisioning of Grafana cover the need. The change writes no code, so it has no build cost. The change deletes no internal code.
