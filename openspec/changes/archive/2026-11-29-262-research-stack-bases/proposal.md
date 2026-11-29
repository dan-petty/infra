# Proposal: #262 Add SearXNG and Crawl4AI shared Kustomize bases

## Why
SearXNG and Crawl4AI currently live directly under `k8s/devops/` in `dan-petty/devops-cli` (#262). Moving them into `dan-petty/infra` as shared bases lets consumers such as `dan-petty/homelab` deploy both services in a dedicated `research` namespace using pinned release tags and Renovate updates.

## What Changes
- Add the shared Kustomize base `k8s/bases/searxng/` (Deployment with `render-settings` init container, ConfigMap, Service, single-type NetworkPolicies, ServiceMonitor, pinned `2026.11.26-b5605b8f2` digest) and test overlay `k8s/tests/searxng/`.
- Add the shared Kustomize base `k8s/bases/crawl4ai/` (Deployment, Service, single-type perimeter egress NetworkPolicy, pinned `0.9.6` digest) and test overlay `k8s/tests/crawl4ai/`.
- Register both test overlays in `.github/workflows/ci.yml` (`kustomize-roots`), document both bases in `k8s/bases/README.md`, and add the SearXNG `regex` versioning rule to `renovate/base.json`.

## Capabilities
### New Capabilities
- `k8s-research-bases`: Shared Kubernetes Kustomize bases, test overlays, CI validation, and Renovate rules for SearXNG and Crawl4AI.

### Modified Capabilities
None.

## Impact
Provides reusable, pinned templates consumed by `dan-petty/homelab` at release `v0.28.0`. The change fits one pull request.

## Feasibility
Confirmed against `kustomize`, `kubeconform -strict`, `kube-linter lint`, `trivy config`, `yamllint --strict`, and `scripts/private-data-scan.sh` on both `k8s/tests/searxng` and `k8s/tests/crawl4ai`.

## Existing Tool Considered
`kubernetes-sigs/kustomize`, `yannh/kubeconform`, `stackrox/kube-linter`, `aquasecurity/trivy`, and `renovatebot/renovate` (all open-source and already wired in CI). No custom tooling is built and no internal code is deleted.
