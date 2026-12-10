# Proposal

## Why

The Argo CD Application `traefik-public` of dan-petty/homelab cannot render, so it holds the condition `ComparisonError` with the sync status `Unknown`, and `make k8s-catalog` of homelab fails on each branch (#506). The Application reads `helm/traefik/values-public.yaml`, whose line 41 sets `providers.kubernetesIngress.allowCrossNamespace: false`; the values schema of chart traefik 43.1.0 names that option under `providers.kubernetesCRD` only (`:44`), so the render stops before any manifest exists. No check of infra renders the overlay with the chart schema, so the key passed the checks of #498.

## What Changes

- Remove `providers.kubernetesIngress.allowCrossNamespace: false` from `helm/traefik/values-public.yaml` and keep `providers.kubernetesCRD.allowCrossNamespace: false`, the key that the chart schema accepts.
- Add `tests/test-traefik-values.sh`: it renders `helm/traefik/values.yaml` and then `helm/traefik/values-public.yaml` with the latest upstream `traefik` chart, the way the Application gives its value files, so the chart values schema checks the overlay. It asserts the argument `--providers.kubernetesingress.ingressClass=traefik-public` of the Deployment, which only the overlay sets. It also asserts that the chart refuses a copy of the overlay that sets the Ingress key again, with the schema error of that key.
- Run the script in the job `K8s run`: add it to the `k8s` filter and to the `check-targets` of `.github/workflows/ci.yml`.
- Name the check in `README.md`, and describe the overlay and its check in `helm/README.md`.
- The change fits one pull request.
- The change is not **BREAKING**: the overlay holds one key less, no input of a template changes, and a consumer reads the same value files in the same order.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `k8s-public-ingress-plane`: The public Traefik overlay renders with the chart values schema, CI renders the public Traefik overlay, Pending an agent after the release.

## Impact

- Code: `helm/traefik/values-public.yaml`, `tests/test-traefik-values.sh`, `.github/workflows/ci.yml`
- Documents: `README.md`, `helm/README.md`
- Consumers: the Application `traefik-public` of dan-petty/homelab, which pins infra at `v0.39.0` (dan-petty/homelab#1232), renders and syncs once its pin moves to a release that holds this change. No other consumer reads the overlay.
- No new tool, no new dependency, and no change of a chart version.

## Feasibility

- `helm template traefik-public traefik --repo https://traefik.github.io/charts --version 43.1.0 -f helm/traefik/values.yaml -f helm/traefik/values-public.yaml` exits 1 with Helm v4.3.3 at commit `636c1cf`. At that commit, the branch held only the scaffold of this change on top of `3295f13`. The error is `Error: values don't meet the specifications of the schema(s) in the following chart(s): traefik: - at '/providers/kubernetesIngress': additional properties 'allowCrossNamespace' not allowed`. Thus the premise of #506 holds. The failure comes from the chart values schema, not from a template.
- The same command with line 41 of the overlay removed exits 0 and prints the 9 objects of the chart. Thus the chart schema accepts the rest of the overlay, also the CRD key at `:44`. The Deployment has the argument `--providers.kubernetesingress.ingressClass=traefik-public`, which only the overlay sets, so the overlay reaches the render. The verification of task 1.2 runs this command again.
- The same command with no `--version` exits 0 and prints the label `helm.sh/chart: traefik-43.1.0`. Thus the latest upstream chart of today is the chart that the Application fails on. A check that follows the latest chart reproduces the failure now.
- `helm/traefik/test-chart/Chart.yaml` floats on `version: "*"` with no committed `Chart.lock`. `helm/README.md:8-11` says that CI validates each values template against the latest upstream chart (#477). Thus a render of the overlay follows the model of the folder.
- The test chart does not cover the overlay: `scripts/k8s-validate.sh` of dan-petty/github-workflows v0.12.0 (`chart_inputs`) gives a test chart the file `../values.yaml` under the name of its dependency, and `helm/traefik/test-chart/ci/` holds `test-values.yaml` only, so no job renders `values-public.yaml` today.
- The place of the check: `.github/workflows/ci.yml:38-45` gives the `k8s` filter, which holds `helm/**` and each test script of the job, and `:135-137` gives the `check-targets` of the job `k8s-validate` (check `K8s run`). `k8s-validate.yml` of v0.12.0 runs each line of `check-targets` as an executable file below the repository root, with the minutes of its second field, in the devtools image on a GitHub-hosted runner, which has network access. The call keeps `timeout-minutes: 15`: the three lines and 5 minutes sum to 14.
- The consumer side: the Application `traefik-public` reads `helm/traefik/values-public.yaml` at the infra pin `v0.39.0` (dan-petty/homelab#1232, merged 2026-12-10T05:50Z), so the change reaches it through the next release of infra and the Renovate update of that pin. No file of homelab is part of this change.

## Existing Tool Considered

Helm (https://github.com/helm/helm), Apache-2.0, which the alternatives check of #506 records as `in-use`: `helm template` reads the `values.schema.json` of the chart and stops on a key that the chart does not name, with no cluster and a non-zero exit. The change builds no validator; it adds a shell script of about 40 lines that calls `helm template`, at a cost of about 10 minutes to write, keep and fix, and it deletes no internal code. The lack that the check records, no offline mode, does not block the check: the job `K8s run` has network access, and each render of the test chart of `helm/` already fetches its chart.

## Dependencies

None.
