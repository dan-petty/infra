# Proposal: pin the images of the Prometheus and Argo CD values by digest

## Why
The values templates `helm/prometheus/values.yaml` and `helm/argo-cd/values.yaml` name the sidecar `rule-loader` and the Valkey of Argo CD by a tag and no digest (#336). A tag can move, so two syncs of one release can run two images. A consumer that requires a digest for each image cannot give one, because the consumer does not own this value (dan-petty/homelab#718).

## What Changes
- `helm/prometheus/values.yaml`: the image of `rule-loader` names the tag `2.14.3` and the digest of that tag.
- `helm/argo-cd/values.yaml`: `redis.image.tag` names the tag `9.2.1-alpine` and the digest of that tag.

## Capabilities
### New Capabilities
- `argo-cd-values`: the Valkey image of the Argo CD values template is an immutable reference.

### Modified Capabilities
- `prometheus-rule-loader`: the sidecar image is an immutable reference.

## Impact
- A consumer takes the change with the next release. The new image references restart the Prometheus pod and the Argo CD Valkey pod once.
- The helm-values manager of Renovate moves the tag and the digest together.
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-02: the registry `docker.io` gives the index `sha256:52d311dcedd587421a236c4d6c621f05614c40a51386e955e0699dca97ec0880` for `kiwigrid/k8s-sidecar:2.14.3` and `sha256:3ad5a213cb1bc2fd4a113c89b6248a88655a6bf1dda69519d04e03cd3e3d2742` for `valkey/valkey:9.2.1-alpine`. `helm template` of the chart argo-cd 10.20.2 renders the Valkey image as `valkey/valkey:9.2.1-alpine@sha256:<digest>`.

## Existing Tool Considered
Renovate, in use, updates the tag and the digest of an image string in a values file. The change builds no code and deletes no code.
