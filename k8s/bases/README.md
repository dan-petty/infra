# Kustomize bases

Each folder `k8s/bases/<base>/` is one Kustomize base: a set of Kubernetes manifests that a
consumer builds into its own overlay. A base holds no value of one environment. It uses the
placeholder `<domain>` for a domain, and the consumer sets its own value in a patch.

Each base has a test overlay in `k8s/tests/<base>/`, with `example.com` and RFC 5737 values. The job
`k8s-validate` of CI builds the test overlay and checks the result (README.md, "Checks").

The README of each base names its consumers.

| Base | Content | Consumers |
| --- | --- | --- |
| `example` | A ConfigMap and a PersistentVolumeClaim: the fixture of the checks. | None. |
| [`valkey`](valkey/README.md) | One Valkey store for a cache or a queue: a Deployment, a Service, two NetworkPolicies and the settings in a ConfigMap. | None yet. Planned: dan-petty/homelab#88, a service queue store and the stores of devops-cli. |
| [`service-repos`](../../docs/service-repos.md) | The ApplicationSets `service-tenants` and `service-workloads`, the AppProject `services-admin` and the ImageUpdater `service-repos`: each service repository from one services entry. | dan-petty/homelab (planned, dan-petty/homelab#80). |
| [`cloudflared`](cloudflared/README.md) | The Cloudflare tunnel connector: a Deployment, a PodDisruptionBudget and two NetworkPolicies. | dan-petty/homelab (dan-petty/homelab#89). |
| [`cloudflared-public`](cloudflared-public/README.md) | The connector of a dedicated public Cloudflare tunnel, with restricted egress. | dan-petty/homelab#1225. |
| [`otel-ingest`](otel-ingest/README.md) | The NetworkPolicies, the ResourceQuota and the LimitRange of the isolated namespace `otel-ingest`. | dan-petty/homelab#1225. |
| [`searxng`](searxng/README.md) | SearXNG metasearch engine returning JSON, with a ServiceMonitor and single-type NetworkPolicies. | dan-petty/homelab (namespace `research`). |
| [`browser`](browser/README.md) | A Playwright server that gives each client its own browser, behind single-type NetworkPolicies. | dan-petty/homelab (namespace `research`). |
| [`agent-sandbox`](agent-sandbox/README.md) | A namespace for AI agents that run commands: gVisor, one gateway with a site list and the model key, and an admission policy. | None yet. |
| `gateway-api-crds` | The standard channel of the Gateway API CRDs. | dan-petty/homelab#1837. |
| [`agentgateway-controller`](agentgateway-controller/README.md) | The `events` permission of the agentgateway controller in its own namespace. | dan-petty/homelab. |
| [`agentgateway-public`](agentgateway-public/README.md) | The public `Gateway` of agentgateway: proxy parameters, default limits, headers and NetworkPolicies. | dan-petty/homelab#1838. |
| [`agentgateway-private`](agentgateway-private/README.md) | The private `Gateway` of agentgateway: proxy parameters, the access log fields and a NetworkPolicy. | dan-petty/homelab#1837. |

A consumer pins a base at a release tag of infra:

```yaml
resources:
  - https://github.com/dan-petty/infra//k8s/bases/<base>?ref=vX.Y.Z
```
