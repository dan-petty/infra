## ADDED Requirements

### Requirement: A service tenant uses only its own public hosts
The component `tenant-public-route-hosts` SHALL refuse an `HTTPRoute` or a `GRPCRoute` of a service tenant on the Gateway `public` when the route names no host, or a host that the annotation `public-ingress-hostnames` of its namespace does not hold. A tenant namespace without the annotation SHALL permit no host.

#### Scenario: A route for the host of another service
- **WHEN** an agent runs `kubectl create --dry-run=server` for such a route in a tenant namespace
- **THEN** the API server refuses the route, and the message names the permitted hosts

#### Scenario: The chart and the policy use one annotation
- **WHEN** `tests/test-agentgateway-bases.sh` renders the chart, the Gateway and the component
- **THEN** the Gateway and the binding select the namespace of the chart, and the policy reads the annotation that the chart writes
