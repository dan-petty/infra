# Design

## Decisions
- The public `Gateway` sets the rate limit, because an admission policy sees only the route.
- The bucket holds `requests` plus `burst`, so 2 in a second with a burst of 58 keeps the limit of Traefik.
- The proxy image has its digest in `AgentgatewayParameters`, because the public plane refuses an unpinned image.
- `rbac.gatewayNamespaces` binds the write role in the 2 gateway namespaces only.

## Rejected alternatives
- A rate limit check in the admission policy: it cannot read the policy objects of a route.
