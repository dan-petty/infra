# Proposal: pin the cloudflared base image by digest

## Why
The base `k8s/bases/cloudflared` names its image by a tag and no digest (#314). A tag can move, so two syncs of one commit can run two images. A consumer that requires a digest for each image cannot give one, because it does not name this image (dan-petty/homelab#717).

## What Changes
- `k8s/bases/cloudflared/kustomization.yaml`: `images` gives the image the tag `2026.11.2` and the digest of that tag, as the other bases do. `deployment.yaml` names the repository only.

## Capabilities
### New Capabilities
- `k8s-cloudflared-base`: the image reference of the shared base of the Cloudflare tunnel connector.

## Impact
- A consumer takes the change with the next release. The new image reference restarts the pods of the Deployment.
- Renovate moves the tag and the digest together. A consumer that replaces the image with its own `images` entry keeps its choice.
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-01:
- The registry `docker.io` gives the index `sha256:55c7e3e8d89d5e8d20b75a82f3602cbf98e06db406e73e282073cfdc5a9a3af6` for `cloudflare/cloudflared:2026.11.2`.
- `kustomize build k8s/tests/cloudflared` renders the image with the tag and that digest.

## Existing Tool Considered
Renovate, in use, updates the tag and the digest of a `newTag` of its `kustomize` manager. The change builds no code and deletes no code.
