## ADDED Requirements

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
