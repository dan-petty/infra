# k8s-public-ingress-plane Specification

## Purpose

Provide reusable Kustomize bases and components for an isolated public Cloudflare ingress plane, remote OTLP telemetry ingestion, and cluster-wide CEL admission guards.

## Requirements

### Requirement: The four public Kustomize roots validate cleanly

`k8s/bases/cloudflared-public`, `k8s/bases/otel-ingest`, `k8s/components/public-admission-policies`, and `k8s/components/public-service` MUST render valid single-type NetworkPolicies, quotas, and CEL `ValidatingAdmissionPolicy` resources with zero schema, lint, or security findings.

#### Scenario: CI validates all four public ingress Kustomize roots
- **WHEN** `kubectl kustomize`, `kubeconform -strict`, `kube-linter`, `trivy config`, and `tests/test-k8s-bases.sh` run on `k8s/tests/cloudflared-public`, `k8s/tests/otel-ingest`, `k8s/tests/public-admission-policies`, and `k8s/tests/public-service`
- **THEN** every root exits 0 with zero schema, lint, or HIGH/CRITICAL misconfiguration findings.
