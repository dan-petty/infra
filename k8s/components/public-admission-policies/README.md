# public-admission-policies

Native Kubernetes CEL `ValidatingAdmissionPolicy` rules for cluster-wide public ingress hardening (devops-cli ADR 0064):

- `forbid-external-services`: refuses `NodePort`, `LoadBalancer`, and `spec.externalIPs`.
- `require-public-ingress-guardrails`: refuses `traefik-public` Ingresses without a `rate-limit` middleware or with wildcard/empty hosts.
- `require-public-route-guardrails`: refuses an `HTTPRoute` of the public `Gateway` with wildcard or empty hosts.
- `require-image-digests`: refuses pods without `@sha256:` image digests.

Consumers attach `ValidatingAdmissionPolicyBinding` objects with their namespace selectors (roll out in `["Audit", "Warn"]` before enabling `["Deny", "Audit"]`).

## Consumers

- `dan-petty/homelab` (`dan-petty/homelab#1225`) at a release tag.
