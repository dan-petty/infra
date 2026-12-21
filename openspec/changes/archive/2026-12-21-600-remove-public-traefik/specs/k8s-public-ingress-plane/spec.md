## ADDED Requirements

### Requirement: The four public Kustomize roots validate cleanly

`k8s/bases/cloudflared-public`, `k8s/bases/otel-ingest`, `k8s/components/public-admission-policies`, and `k8s/components/public-service` MUST render valid single-type NetworkPolicies, quotas, and CEL `ValidatingAdmissionPolicy` resources with zero schema, lint, or security findings.

#### Scenario: CI validates all four public ingress Kustomize roots
- **WHEN** `kubectl kustomize`, `kubeconform -strict`, `kube-linter`, `trivy config`, and `tests/test-k8s-bases.sh` run on `k8s/tests/cloudflared-public`, `k8s/tests/otel-ingest`, `k8s/tests/public-admission-policies`, and `k8s/tests/public-service`
- **THEN** every root exits 0 with zero schema, lint, or HIGH/CRITICAL misconfiguration findings.

## REMOVED Requirements

### Requirement: Isolated public ingress, telemetry ingest, and admission guard templates validate cleanly
**Reason**: The base `public-ingress-middlewares` is deleted, so the list of roots changes. The requirement "The four public Kustomize roots validate cleanly" replaces it.
**Migration**: None.

### Requirement: The public Traefik overlay renders with the chart values schema
**Reason**: The public Traefik is gone. The Gateway `public` of agentgateway replaces it.
**Migration**: None. The overlay `helm/traefik/values-public.yaml` and `tests/test-traefik-values.sh` are deleted.

### Requirement: CI renders the public Traefik overlay
**Reason**: The overlay and its test are deleted.
**Migration**: None.

### Requirement: Pending an agent after the release
**Reason**: The Application `traefik-public` of dan-petty/homelab is removed, so no live proof of it remains.
**Migration**: None.
