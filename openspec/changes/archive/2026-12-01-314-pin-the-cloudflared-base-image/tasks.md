# Tasks

## 1. The image names its digest

Kind: other.

- [x] 1.1 Give the image its tag and digest in `images` of `k8s/bases/cloudflared/kustomization.yaml`
  - Verification: `$ mise exec -- kustomize build k8s/tests/cloudflared` renders the image with its tag and digest

## Workflow follow-up

- A consumer takes the release that holds the change (dan-petty/homelab#717).
