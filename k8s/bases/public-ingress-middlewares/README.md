# public-ingress-middlewares

Reusable Traefik edge middlewares (`public-security-headers`, `public-in-flight`, `public-rate-limit`, `otlp-body-cap`) and single-type kube-router NetworkPolicies for `traefik-public` in namespace `ingress-public` (devops-cli ADR 0064).

## Consumers

- `dan-petty/homelab` (`ingress-public`, `dan-petty/homelab#1225`) at a release tag.
