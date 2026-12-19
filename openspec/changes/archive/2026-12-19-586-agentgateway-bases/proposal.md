# Proposal: #586

## Why
agentgateway replaces Traefik in the repositories of the owner (devops-cli ADR 0078, #586). The templates install and assume Traefik, and no public guardrail checks an `HTTPRoute`.

## What Changes
- Add the bases `gateway-api-crds`, `agentgateway-public` and `agentgateway-private`, and the values `helm/agentgateway`.
- Add the admission policy `require-public-route-guardrails`.
- Allow `HTTPRoute` in the AppProject of `charts/service-tenant`.

The Traefik templates stay until each consumer has moved. No code is deleted. The change fits one pull request.

## Capabilities
- New: `k8s-agentgateway-bases`.

## Impact
A consumer can serve a route through either controller. A public route that needs an in-flight limit for each client stays on Traefik.

## Feasibility
A k3s v1.34.3 API server with the agentgateway v1.8.1 controller and proxy accepted each object. The proxy gave HTTP 429 after 60 requests of one client and HTTP 413 for a 200 kB body. Release v1.8.1 has no in-flight limit for each client (agentgateway#3350).

## Existing Tool Considered
agentgateway and the Kubernetes Gateway API, with their published charts and CRDs. Nothing is built.
