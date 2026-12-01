# k8s-cloudflared-base Specification

## Purpose

The shared base of the Cloudflare tunnel connector names one immutable image, so each sync of a release runs the same image.

## Requirements

### Requirement: The image names its digest
The Deployment of `k8s/bases/cloudflared` SHALL name its image by a tag and the `sha256` digest of that tag.

#### Scenario: The render of the test overlay
- **WHEN** `kustomize build k8s/tests/cloudflared` runs.
- **THEN** The validator command renders the image of the Deployment as `<tag>@sha256:<digest>`.
