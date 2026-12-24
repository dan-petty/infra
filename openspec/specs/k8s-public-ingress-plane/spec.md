# k8s-public-ingress-plane Specification

## Purpose

Provide reusable Kustomize bases and components for an isolated public Cloudflare ingress plane, remote OTLP telemetry ingestion, and cluster-wide CEL admission guards.

## Requirements

### Requirement: The four public Kustomize roots validate cleanly

`k8s/bases/cloudflared-public`, `k8s/bases/otel-ingest`, `k8s/components/public-admission-policies`, and `k8s/components/public-service` MUST render valid single-type NetworkPolicies, quotas, and CEL `ValidatingAdmissionPolicy` resources with zero schema, lint, or security findings.

#### Scenario: CI validates all four public ingress Kustomize roots
- **WHEN** `kubectl kustomize`, `kubeconform -strict`, `kube-linter`, `trivy config`, and `tests/test-k8s-bases.sh` run on `k8s/tests/cloudflared-public`, `k8s/tests/otel-ingest`, `k8s/tests/public-admission-policies`, and `k8s/tests/public-service`
- **THEN** every root exits 0 with zero schema, lint, or HIGH/CRITICAL misconfiguration findings.

### Requirement: A service tenant uses only its own public hosts
The component `tenant-public-route-hosts` SHALL refuse an `HTTPRoute` or a `GRPCRoute` of a service tenant on the Gateway `public` when the route names no host, or a host that the annotation `public-ingress-hostnames` of its namespace does not hold. A tenant namespace without the annotation SHALL permit no host.

#### Scenario: A route for the host of another service
- **WHEN** an agent runs `kubectl create --dry-run=server` for such a route in a tenant namespace
- **THEN** the API server refuses the route, and the message names the permitted hosts

#### Scenario: The chart and the policy use one annotation
- **WHEN** `tests/test-agentgateway-bases.sh` renders the chart, the Gateway and the component
- **THEN** the Gateway and the binding select the namespace of the chart, and the policy reads the annotation that the chart writes
