# Proposal: #593

## Why
The public Gateway of agentgateway must hold the limits of the public Traefik. agentgateway v1.8.1 has no in-flight limit for each client. The owner accepted on 2026-12-20 to bound a client with other limits.

## What Changes
- The policy of the public Gateway gets a request timeout, a body limit and a limit of concurrent requests for the proxy.
- The NetworkPolicy of `otel-ingest` admits the pods of the public Gateway.
- The README names what v1.8.1 cannot do.

## Capabilities
- `k8s-agentgateway-bases`: the public Gateway limits time, body and concurrency.

## Impact
No route uses the Gateway yet, so no traffic changes.

## Feasibility
The CRD of v1.8.1 holds `traffic.timeouts.request`, `traffic.buffer.request.maxBytes` and `frontend.http.maxConcurrentRequests`. `kustomize build` renders them and the checks of `tests/test-agentgateway-bases.sh` pass.

## Existing Tool Considered
The policy kind of agentgateway sets each limit. Nothing new is built.
