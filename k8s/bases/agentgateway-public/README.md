# agentgateway-public

The public plane of agentgateway in `ingress-public` (devops-cli ADR 0064 and ADR 0078): the `Gateway` `public`, its proxy parameters, the default policy of its routes and its NetworkPolicies. Build it with `namespace: ingress-public`.

## Prerequisites

- `../gateway-api-crds`, the chart `agentgateway-crds` and the chart `agentgateway` with [`helm/agentgateway/values.yaml`](../../../helm/agentgateway/values.yaml).
- The component `public-admission-policies`, with a binding of `require-public-route-guardrails`. Bind it before the first route.
- The component `tenant-public-route-hosts`, before a services entry sets `publicRoutes`.

## Use

Label a namespace `public-ingress-routes: "true"` so that its `HTTPRoute` objects attach. For a service tenant, the chart [`service-tenant`](../../../charts/service-tenant/README.md) writes the label from `publicRoutes`. Also label each backend pod `public-ingress-target: "true"`. Send the tunnel to `http://public.ingress-public.svc.cluster.local:8080`.

Each route gets the limits and the security headers of the Gateway (see Limits). Give a route a smaller body size with a policy of its own:

```yaml
apiVersion: agentgateway.dev/v1alpha1
kind: AgentgatewayPolicy
metadata:
  name: example-body
spec:
  targetRefs:
    - group: gateway.networking.k8s.io
      kind: HTTPRoute
      name: example
  traffic:
    buffer:
      request:
        maxBytes: 65536
```

## Limits

The Gateway sets these limits on each route. A route policy replaces a field that it also sets.

| Limit | Value | Answer |
| --- | --- | --- |
| Rate for each client (`Cf-Connecting-Ip`) | 120 requests a minute (2 a second, burst 58, bucket 60), on each proxy replica | HTTP 429 |
| Body of a request | 4 MiB | HTTP 413 |
| Time to the response headers | 30 seconds | HTTP 504 |
| Concurrent requests of one proxy replica | 200 | HTTP 503 |

agentgateway v1.8.1 has no in-flight limit for each client. The time limit and the rate limit keep one client from holding many slots, and the limit of the proxy keeps all clients together from using all of them. A limit for each client needs a release with [agentgateway#3350](https://github.com/agentgateway/agentgateway/pull/3350).
