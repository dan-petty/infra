# agentgateway-public

The public plane of agentgateway in `ingress-public` (devops-cli ADR 0064 and ADR 0078): the `Gateway` `public`, its proxy parameters, the default policy of its routes and its NetworkPolicies. Build it with `namespace: ingress-public`.

## Prerequisites

- `../gateway-api-crds`, the chart `agentgateway-crds` and the chart `agentgateway` with [`helm/agentgateway/values.yaml`](../../../helm/agentgateway/values.yaml).
- The component `public-admission-policies`, with a binding of `require-public-route-guardrails`. Bind it before the first route.

## Use

Label a namespace `public-ingress-routes: "true"` so that its `HTTPRoute` objects attach, and label each backend pod `public-ingress-target: "true"`. Send the tunnel to `http://public.ingress-public.svc.cluster.local:8080`.

Each route gets the rate limit and the security headers of the Gateway. Give a route a smaller body size with a policy of its own:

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

## Limit

agentgateway v1.8.1 has no in-flight limit for each client. Do not move a route that needs one until a stable release has [agentgateway#3350](https://github.com/agentgateway/agentgateway/pull/3350).
