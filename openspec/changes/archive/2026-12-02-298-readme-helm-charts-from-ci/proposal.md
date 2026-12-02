# Proposal: read the Helm charts of the local K8s command from ci.yml

## Why
The local command of the job `K8s run` in `README.md` ("Checks") does not check what the job checks (#298). The input `helm-charts` of the job `k8s-validate` in `.github/workflows/ci.yml` names 18 charts. The value `HELM_CHARTS` of the README command named 3 of them. Thus a local run could pass while the CI job fails, and each new chart needed a second edit by hand.

## What Changes
- The `K8s run` row of `README.md` sets `HELM_CHARTS` with `yq -r '.jobs["k8s-validate"].with["helm-charts"]' .github/workflows/ci.yml`. One list serves the CI job and the local run.
- The section "Tools" of `README.md` names `yq` as a tool of that command.
- The change alters only documentation, so it has no spec delta (`skip_specs: true`).

## Capabilities
None (documentation only).

## Impact
A local run of the `K8s run` command checks each chart of the input `helm-charts`. A chart that a change adds to `ci.yml` needs no edit of `README.md`. The change fits one pull request.

## Feasibility
Confirmed on 2026-12-02 with command output:

- `yq --version` prints `yq (https://github.com/mikefarah/yq/) version v4.54.3`, and `mise.toml` of dan-petty/devtools pins `yq = "4.54.3"`.
- The `yq` expression prints 18 non-empty lines, from `charts/example` to `helm/argocd-image-updater/test-chart`.
- The README command, run with `../github-workflows` at the tag `v0.8.1` (the pin of `ci.yml`), exits 0 and prints the line `helm lint and helm template <chart>` for each of the 18 charts.
- The jobs `K8s run mattermost-operator` and `K8s run pyroscope` check one chart each, with their own inputs. This change does not cover them.

## Existing Tool Considered
`yq` (mikefarah/yq, MIT, maintained) reads the input from `ci.yml`. The devtools image already holds it. The change builds no code and deletes no internal code.
