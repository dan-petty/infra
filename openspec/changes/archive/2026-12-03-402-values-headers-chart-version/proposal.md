# Proposal: #402

## Why

The header of eleven `helm/<chart>/values.yaml` files names a chart version on line 2 (#402). Renovate updates the pin of the test chart only, so each copy goes stale at the next update. Five copies already differ from the pin: argo-workflows, loki, otel-collector, prometheus and traefik. Six match today and go stale at the next update: cert-manager, cloudnative-pg, gitea, plugin-barman-cloud, prometheus-operator-crds and tempo. #396 fixed the same defect for k8s-monitoring.

## What Changes

- Remove the chart version from line 2 of the eleven files. Each line keeps the chart name, for example `# Chart: loki`.
- Add the capability `helm-values-headers` with one requirement.
- Change no other line of the eleven files. The change fits one pull request.

## Capabilities

### New Capabilities

- `helm-values-headers`: The header of a values template names no chart version

### Modified Capabilities

None.

## Impact

- Code: line 2 of `helm/{argo-workflows,cert-manager,cloudnative-pg,gitea,loki,otel-collector,plugin-barman-cloud,prometheus,prometheus-operator-crds,tempo,traefik}/values.yaml` (comment lines only)

## Feasibility

- A search of the repository, outside the archive of OpenSpec changes, finds no script, test, check, workflow or document that reads the `# Chart:` header. Only the spec of k8s-monitoring-values names the line, and it requires no version.
- A search of line 2 and of the other header lines of `helm/*/values.yaml` finds no other chart version in a header.
- `helm/argo-cd`, `helm/argocd-image-updater`, `helm/grafana` and `helm/k8s-monitoring` hold no version in the header now.

## Existing Tool Considered

Renovate (open, maintained) already updates the pin of each test chart. It does not update a version in a YAML comment. The change removes the second copy, so Renovate keeps the only one. It builds no code.

## Dependencies

None.
