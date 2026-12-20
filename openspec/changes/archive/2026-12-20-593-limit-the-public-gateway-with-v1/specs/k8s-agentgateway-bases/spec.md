## ADDED Requirements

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
