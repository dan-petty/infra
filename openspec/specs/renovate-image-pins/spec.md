# renovate-image-pins Specification

## Purpose

Each image of a Kustomize base or component has one pin, which Renovate updates.

## Requirements

### Requirement: A Deployment leaves its image pin to kustomization.yaml
Each Deployment under `k8s/bases/` and `k8s/components/` whose `kustomization.yaml` sets `images:` SHALL keep its `image:` with no tag and no digest, so that Renovate updates one pin.

#### Scenario: The Deployments have no pin of their own
- **WHEN** `tests/test-k8s-bases.sh` runs
- **THEN** the case of the Deployments passes: each `image:` of such a Deployment has no tag and no digest
