# k8s-agentgateway-bases Specification

## Purpose

The shared agentgateway templates that serve HTTP routes through the Gateway API (devops-cli ADR 0078).

## Requirements

### Requirement: The public plane limits and guards each route
The public `Gateway` SHALL limit the request rate of each client, and the admission policy SHALL refuse a public `HTTPRoute` with no explicit host.

#### Scenario: A route with a wildcard host
- **WHEN** a consumer with a `Deny` binding creates a public `HTTPRoute` with a wildcard host
- **THEN** the API server refuses it, which a server dry run shows

### Requirement: The proxy meets the rules of the public plane
The proxy that a base makes SHALL have a `ClusterIP` Service, an image with a digest and the seccomp profile `RuntimeDefault`.

#### Scenario: A rendered base
- **WHEN** `tests/test-agentgateway-bases.sh` builds the test overlays
- **THEN** each of these cases passes

### Requirement: The private Gateway keeps the headers of the application
The private `Gateway` SHALL set no response header on each of its routes.

#### Scenario: A rendered private base
- **WHEN** `tests/test-agentgateway-bases.sh` builds the private overlay
- **THEN** its policy sets no header

### Requirement: The public Gateway limits time, body and concurrency
The default policy of the public Gateway SHALL set a request timeout, a limit of the request body and a limit of concurrent requests for the proxy.

#### Scenario: The rendered policy holds the limits
- **WHEN** `kustomize build k8s/tests/agentgateway-public` runs
- **THEN** the policy holds `traffic.timeouts.request`, `traffic.buffer.request.maxBytes` and `frontend.http.maxConcurrentRequests`

### Requirement: The otel-ingest policy admits the public Gateway
The ingress NetworkPolicy of `otel-ingest` SHALL admit the pods that carry the label `gateway.networking.k8s.io/gateway-name: public` in `ingress-public`.

#### Scenario: The rendered policy names the Gateway label
- **WHEN** `kustomize build k8s/tests/otel-ingest` runs
- **THEN** the first ingress rule names that label

### Requirement: No public root names Traefik
The built public roots `otel-ingest`, `cloudflared-public`, `public-service`, `public-admission-policies` and `agentgateway-public` SHALL name no Traefik object or selector.

#### Scenario: The rendered roots hold no Traefik name
- **WHEN** `kustomize build` runs on each of these roots under `k8s/tests`
- **THEN** the output does not hold the word `traefik`

### Requirement: The public-service policy admits the public Gateway
The ingress NetworkPolicy of the component `public-service` SHALL admit the pods that carry the label `gateway.networking.k8s.io/gateway-name: public` in `ingress-public` on TCP 8080.

#### Scenario: The rendered policy names the Gateway label
- **WHEN** `kustomize build k8s/tests/public-service` runs
- **THEN** the first ingress rule names that label

### Requirement: The controller can record its events
The base `agentgateway-controller` SHALL grant the `ServiceAccount` of the controller the verbs `create` and `patch` on core `events` in namespace `agentgateway-system`, and no other permission.

#### Scenario: A rendered controller base
- **WHEN** `tests/test-agentgateway-bases.sh` builds the controller overlay
- **THEN** its `Role` holds one rule for `events`, and its `RoleBinding` names the `ServiceAccount` `agentgateway`
