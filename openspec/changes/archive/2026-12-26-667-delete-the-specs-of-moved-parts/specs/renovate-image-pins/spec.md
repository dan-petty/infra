## ADDED Requirements

### Requirement: A Deployment leaves its image pin to kustomization.yaml
Each Deployment under `k8s/bases/` and `k8s/components/` whose `kustomization.yaml` sets `images:` SHALL keep its `image:` with no tag and no digest, so that Renovate updates one pin.

#### Scenario: The Deployments have no pin of their own
- **WHEN** `tests/test-k8s-bases.sh` runs
- **THEN** the case of the Deployments passes: each `image:` of such a Deployment has no tag and no digest

## REMOVED Requirements

### Requirement: The Kubernetes managers pin the digest of an image
**Reason**: `renovate/k8s.json` of infra only extends the preset of dan-petty/github-workflows (#477), and `tests/test-renovate-presets.sh` does not exist in infra.
**Migration**: The requirement "A Deployment leaves its image pin to kustomization.yaml" keeps the part that `tests/test-k8s-bases.sh` checks. dan-petty/github-workflows holds the preset and its test.

### Requirement: The CloudNativePG manager reads a pinned digest
**Reason**: `renovate/k8s.json` of infra only extends the preset of dan-petty/github-workflows (#477), and `tests/test-renovate-presets.sh` does not exist in infra.
**Migration**: None. dan-petty/github-workflows holds the preset and its test.
