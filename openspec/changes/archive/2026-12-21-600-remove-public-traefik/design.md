# Design

## Decisions
- The policy `cloudflared-public-to-agentgateway` stays in the base `agentgateway-public`. The base `cloudflared-public` only drops its Traefik rule, so no order of the two Applications cuts the tunnel.
- The policy `require-public-ingress-guardrails` checks only Ingress objects of class `traefik-public`, so it goes with the controller. The route policy `require-public-route-guardrails` replaces it.

## Rejected alternatives
- Move the Gateway egress rule into `cloudflared-public`: a sync of that base before the other would cut the tunnel for a short time.
