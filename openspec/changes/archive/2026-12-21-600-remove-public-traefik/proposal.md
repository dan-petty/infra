# Proposal: #600

## Why
The public plane runs on the agentgateway Gateway `public`. The public Cloudflare tunnel sends all hooks traffic to it, and the public Traefik gets no requests. The public Traefik pieces of this repository are dead code.

## What Changes
- Remove the base `public-ingress-middlewares`, the overlay `helm/traefik/values-public.yaml`, `tests/test-traefik-values.sh` and the admission policy `require-public-ingress-guardrails`.
- Remove the Traefik rules of the NetworkPolicies of `otel-ingest`, `cloudflared-public` and `public-service`. The Gateway rules stay.
- Remove the removed paths from the CI lists and the READMEs.

## Capabilities
- Modified: `k8s-public-ingress-plane`, `k8s-agentgateway-bases`.

## Impact
The homelab Application `traefik-public` and the binding of `require-public-ingress-guardrails` must go in the homelab pull request that takes the release with this change. The private Traefik is not changed.

## Feasibility
The live check shows signed GitHub deliveries pass through the Gateway and the public Traefik counts 0 requests.

## Existing Tool Considered
None needed. This change only deletes files.
