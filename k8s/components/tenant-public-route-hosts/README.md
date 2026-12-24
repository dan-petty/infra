# tenant-public-route-hosts

The `ValidatingAdmissionPolicy` `limit-tenant-public-route-hosts` and its binding. They limit the
hosts that a service tenant can use on the Gateway `public` (devops-cli ADR 0078).

## Why

The Gateway admits each route of a namespace with the label `public-ingress-routes: "true"`, for each
host. An `Exact` path match wins over a prefix match of another route. Thus one tenant with the label
could take the requests of the host of another service.

## The rule

| Item | Value |
| --- | --- |
| Routes | Each `HTTPRoute` and `GRPCRoute` with the Gateway `public` of `ingress-public` as a parent. |
| Namespaces | Each namespace that the chart [`service-tenant`](../../../charts/service-tenant/README.md) makes (label `app.kubernetes.io/name: service-tenant`). |
| Permitted hosts | The annotation `public-ingress-hostnames` of the namespace, which the chart writes from `publicRoutes.hostnames`. |
| Refused | A route with no host, and a route with a host that the annotation does not name. A namespace without the annotation permits no host. |

The binding has the actions `Deny` and `Audit`. The policy does not apply to a platform namespace that
has the label from another source. The policy `require-public-route-guardrails` of the component
[`public-admission-policies`](../public-admission-policies/README.md) covers each of these.

## Check

A server-side dry run shows the rule. The API server must refuse a route for a host outside the list:

```bash
kubectl create --dry-run=server -f - <<'YAML'
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: other-host
  namespace: example
spec:
  parentRefs:
    - name: public
      namespace: ingress-public
  hostnames:
    - other.example.com
YAML
```

## Consumers

None yet. Planned: each cluster with a service tenant that has public routes.
