# searxng

The base `searxng` deploys [SearXNG](https://github.com/searxng/searxng) (AGPL-3.0) as an internal metasearch engine returning JSON (`GET /search?q=<query>&format=json`), with a ServiceMonitor for `/metrics` and single-type NetworkPolicies.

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
```

## Inputs

| Input | Needed | Content |
| --- | --- | --- |
| Namespace | Yes | Set `namespace:` in the consumer overlay. |
| Secret `searxng`, key `SEARXNG_SECRET` | Yes | Server secret key; SearXNG refuses to start with its default key. |
| Secret `searxng-metrics-auth`, keys `username`, `password` | No | Basic-auth credential for OpenMetrics `/metrics`. Without it, `render-settings` writes `''` and `/metrics` is off. |
| Client ingress policies | For cross-namespace callers | `searxng-perimeter-ingress` admits same-namespace pods with `searxng-client: "true"` and namespace `monitoring` on TCP 8080. Add an Ingress NetworkPolicy for external client namespaces. |
| ConfigMap `searxng-settings` | No | Replace or patch `settings.yml` for environment-specific engines or `outgoing.useragent_suffix`. |
