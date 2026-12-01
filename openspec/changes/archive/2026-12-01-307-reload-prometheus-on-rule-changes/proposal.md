# Proposal: reload Prometheus when a rule file changes

## Why
The sidecar `rule-loader` of `helm/prometheus/values.yaml` sets `RELOAD_URL` and `RELOAD_METHOD`, which `kiwigrid/k8s-sidecar` does not read (#307). The sidecar writes the rule file of a ConfigMap and sends no request. Prometheus loads the file only when another event reloads or restarts it, and it reports no error.

## What Changes
- `helm/prometheus/values.yaml`: the sidecar sets `REQ_URL` and `REQ_METHOD`.

## Capabilities
### New Capabilities
- `prometheus-rule-loader`: the load of the rules that a consumer gives as labelled ConfigMaps.

## Impact
- A consumer takes the change with the next release. The new environment of the sidecar restarts the Prometheus pod one time.
- After that, a change of a rule ConfigMap reloads the Prometheus configuration.
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-01:
- The source `src/sidecar.py` of `kiwigrid/k8s-sidecar` 2.14.3 reads `REQ_URL` and `REQ_METHOD`, and no `RELOAD_` variable.
- The image `kiwigrid/k8s-sidecar:2.14.3`, run in Podman with `METHOD=LIST` against a stand-in Kubernetes API with one rule ConfigMap, wrote the file and sent no request with the old names. With the new names it wrote the file and sent one `POST /-/reload`.
- In a consumer cluster, rule files that the sidecar wrote after the last configuration load had no rule in `/api/v1/rules` 13 hours later. One manual `POST /-/reload` loaded them.

## Existing Tool Considered
`kiwigrid/k8s-sidecar`, in use, sends the request itself. The change builds no code and deletes no code.
