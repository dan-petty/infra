# Tasks

## 1. The images name their digest

Kind: other.

- [x] 1.1 Give the image of `rule-loader` its digest in `helm/prometheus/values.yaml`
  - Verification: `$ helm template` of the test chart of `helm/prometheus` renders the image of the sidecar as `kiwigrid/k8s-sidecar:2.14.3@sha256:<digest>`
- [x] 1.2 Give `redis.image.tag` its digest in `helm/argo-cd/values.yaml`
  - Verification: `$ helm template` of the test chart of `helm/argo-cd` renders the Valkey image as `valkey/valkey:9.2.1-alpine@sha256:<digest>`

## Workflow follow-up

- A consumer takes the release that holds the change (dan-petty/homelab#718).
