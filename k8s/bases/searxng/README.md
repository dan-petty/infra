# searxng

The base `searxng` deploys [SearXNG](https://github.com/searxng/searxng) (AGPL-3.0) as an internal metasearch engine returning JSON (`GET /search?q=<query>&format=json`), with single-type NetworkPolicies and a hashed `searxng-settings` ConfigMap generated from `settings.yml`.

## Components

| Component | Adds |
| --- | --- |
| [`searxng-monitoring`](../../components/searxng-monitoring/) | ServiceMonitor `searxng` (`/metrics` with basic auth from `searxng-metrics-auth`) and NetworkPolicy `searxng-monitoring-ingress` admitting namespace `monitoring`. |

## Tool comparison

Upstream ships no Helm chart and no Kubernetes manifest (`searxng-docker` is archived). This Kustomize base follows `container/docker-compose.yml` of the upstream repository: a read-only root file system, user 977, `SEARXNG_SECRET`, and the `render-settings` init container for optional `/metrics` basic authentication.

## Consumers

- `dan-petty/homelab` (namespace `research`).

## Use the base

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: research
resources:
  - https://github.com/dan-petty/infra//k8s/bases/searxng?ref=vX.Y.Z
components:
  - https://github.com/dan-petty/infra//k8s/components/searxng-monitoring?ref=vX.Y.Z
configMapGenerator:
  - name: searxng-settings
    behavior: merge
    files:
      - settings.yml
```

## Inputs

| Input | Needed | Content |
| --- | --- | --- |
| Namespace | Yes | Set `namespace:` in the consumer overlay. |
| Secret `searxng`, key `SEARXNG_SECRET` | Yes | Server secret key; SearXNG refuses to start with its default key. |
| `ConfigMap searxng-settings` (`settings.yml`) | No | Defaults keep six keyless engines, disable the limiter, serve `html` and `json`, and use placeholder `https://example.com`. Replace in the overlay via `configMapGenerator` with `behavior: merge` so changes roll the pod. |
| Secret `searxng-metrics-auth`, keys `username`, `password` | With `searxng-monitoring` | Basic-auth credential for OpenMetrics `/metrics`. Without it, `render-settings` writes `''` and `/metrics` is off. |
| Scraper namespace | With `searxng-monitoring` | `searxng-monitoring-ingress` admits namespace `monitoring` on TCP 8080; patch `namespaceSelector` if the consumer uses another namespace. |
| Client ingress policies | For cross-namespace callers | `searxng-perimeter-ingress` admits same-namespace pods with `searxng-client: "true"` on TCP 8080. Add an Ingress NetworkPolicy for external client namespaces. |
| Image or resources | Optional | Override the pinned image tag/digest under `images:` or patch Deployment `searxng` resources/replicas in the overlay. |
