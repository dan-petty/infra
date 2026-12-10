# Proposal: #498

## Why

The private `cloudflared` base permits TCP 6443 egress and targets `kube-system/traefik`, and `helm/traefik/values.yaml` enables `api.dashboard` and `forwardedHeaders.insecure`. Public webhooks, remote OTLP telemetry, and future public services need isolated Kustomize bases, Helm overlay values, and native CEL admission guards (#498, devops-cli ADR 0064).

## What Changes

Adds `k8s/bases/cloudflared-public`, `k8s/bases/public-ingress-middlewares`, `k8s/bases/otel-ingest`, `k8s/components/public-admission-policies`, `k8s/components/public-service`, `helm/traefik/values-public.yaml`, `helm/otel-collector/values-ingest.yaml`, and five `k8s/tests/*` overlays registered in `.github/workflows/ci.yml`. This change fits one pull request.

## Capabilities

### New Capabilities

- `k8s-public-ingress-plane`: isolated `cloudflared-public`, `traefik-public`, `otel-ingest`, DMZ `public-service`, and CEL `ValidatingAdmissionPolicy` templates.

## Impact

- `k8s/bases/`, `k8s/components/`, `k8s/tests/`, `helm/traefik/values-public.yaml`, `helm/otel-collector/values-ingest.yaml`, `.github/workflows/ci.yml`.

## Feasibility

Verified locally and in CI with `tests/test-k8s-bases.sh`, `kubectl kustomize`, `kubeconform -strict`, `kube-linter`, `trivy config` (0 findings), `yamllint --strict`, `actionlint`, and `gitleaks`.

## Existing Tool Considered

Traefik, `cloudflared`, OpenTelemetry Collector Contrib, Kustomize, and native Kubernetes CEL `ValidatingAdmissionPolicy` cover every requirement without custom code.
