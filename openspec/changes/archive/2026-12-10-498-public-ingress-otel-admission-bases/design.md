# Design

## Decisions

1. Layer `helm/traefik/values-public.yaml` and `helm/otel-collector/values-ingest.yaml` on the existing upstream chart templates instead of duplicating floating test charts.
2. Enforce single-type kube-router NetworkPolicies on every base and component, excluding TCP 6443 and all private/link-local CIDRs from `cloudflared-public` egress.
3. Enforce `forbid-external-services`, `require-public-ingress-guardrails`, and `require-image-digests` via native CEL `ValidatingAdmissionPolicy` objects (`failurePolicy: Fail`).

## Rejected alternatives

- **Reuse `k8s/bases/cloudflared/networkpolicy.yaml` for public traffic**: rejected, because lines 39-51 allow TCP 6443 egress and target `kube-system/traefik`.
- **Add a duplicate `helm/traefik-public/test-chart`**: rejected, because `helm/.trivyignore.yaml:94-98` holds an owner-accepted CRITICAL `KSV-0041` judgment scoped to `*-helm-traefik`, and an overlay values file reuses the same chart cleanly.
