# Proposal: #265

## Why
`k8s/bases/searxng/` mixed generic SearXNG manifests with cluster-specific configuration: a static `ConfigMap searxng-settings`, a hardcoded cluster `useragent_suffix`, an unconditional `ServiceMonitor`, and a hardcoded `monitoring` ingress NetworkPolicy rule. Moving to Kustomize parameterization lets `dan-petty/infra` provide clean, reusable bases while consumer overlays apply environment-specific overrides and monitoring components.

## What Changes
- Convert `k8s/bases/searxng/configmap.yaml` into `k8s/bases/searxng/settings.yml` generated via `configMapGenerator` (`name: searxng-settings`) in `k8s/bases/searxng/kustomization.yaml`, using placeholder `outgoing.useragent_suffix: https://example.com`.
- Move `servicemonitor.yaml` and the `searxng-monitoring-ingress` NetworkPolicy out of `k8s/bases/searxng/` into an optional Kustomize component `k8s/components/searxng-monitoring/`.
- Add `k8s/tests/searxng-monitoring/` to validate the monitoring component plus `configMapGenerator` (`behavior: merge`) override behavior in `.github/workflows/ci.yml` (`kustomize-roots`).
- Update `k8s/bases/searxng/README.md`, `k8s/bases/crawl4ai/README.md`, and `k8s/components/README.md` with extension points, client NetworkPolicy notes, and usage instructions.

## Capabilities
- `k8s-research-bases`: Parameterized SearXNG base settings (`configMapGenerator`), extracted optional `searxng-monitoring` component, and documented Crawl4AI extension points.

## Impact
Consumer overlays (such as `dan-petty/homelab/k8s/research/`) that expect Prometheus scraping and custom `settings.yml` opt into `k8s/components/searxng-monitoring` and override `searxng-settings` with `behavior: merge`. No runtime change to SearXNG behavior when the component and settings overlay are composed.

## Feasibility
Verified `configMapGenerator` (`behavior: merge`) and `components` patterns against existing `k8s/bases/valkey/` and `k8s/components/valkey-exporter/` in this repository. All `kustomize build`, `kubeconform -strict`, `kube-linter`, `trivy`, `yamllint`, private-data scan, and CI workflow checks pass.

## Existing Tool Considered
Standard Kubernetes Kustomize (`configMapGenerator` with `behavior: merge` and `kind: Component`) covers overlay parameterization natively without introducing Helm charts or custom templating scripts.
