# Spec Delta

## ADDED Requirements

### Requirement: The public Traefik overlay renders with the chart values schema

`helm/traefik/values-public.yaml` SHALL set only keys that the `values.schema.json` of the upstream `traefik` chart names. It SHALL NOT set `providers.kubernetesIngress.allowCrossNamespace`, which the chart names under `providers.kubernetesCRD` only, so the Application `traefik-public` of dan-petty/homelab renders.

#### Scenario: Render the overlay after the values template

- **WHEN** `tests/test-traefik-values.sh` runs `helm template traefik-public traefik --repo https://traefik.github.io/charts -f helm/traefik/values.yaml -f helm/traefik/values-public.yaml`
- **THEN** the command exits 0 and the script prints no `additional properties 'allowCrossNamespace' not allowed` error

#### Scenario: Render a copy of the overlay that sets the Ingress key again

- **WHEN** `tests/test-traefik-values.sh` renders a copy of `helm/traefik/values-public.yaml` that sets `providers.kubernetesIngress.allowCrossNamespace: false`
- **THEN** the render exits non-zero with `additional properties 'allowCrossNamespace' not allowed` in its error, and the script prints `ok   the chart refuses the Ingress allowCrossNamespace key`

### Requirement: CI renders the public Traefik overlay

The `k8s` filter and the `check-targets` of the job `K8s run` in `.github/workflows/ci.yml` SHALL name `tests/test-traefik-values.sh`, so a change of `helm/traefik/` renders the overlay with the chart values schema.

#### Scenario: A change of the public overlay

- **WHEN** a pull request changes `helm/traefik/values-public.yaml`
- **THEN** the job `K8s run` runs `tests/test-traefik-values.sh` and the check `CI gate` reports its result

### Requirement: Pending an agent after the release

The Application `traefik-public` of dan-petty/homelab SHALL report `Synced` once its pin moves to the infra release that holds this change, and `make k8s-catalog` of dan-petty/homelab SHALL exit 0.

#### Scenario: The live proof in dan-petty/homelab

- **WHEN** the pin of the Application `traefik-public` moves to the infra release that holds this change; start no earlier than that merge and no later than the end of the retention window of the cluster monitoring data
- **THEN** `kubectl -n argocd get application traefik-public -o jsonpath='{.status.sync.status}'` prints `Synced` and `make k8s-catalog` in a checkout of dan-petty/homelab exits 0
