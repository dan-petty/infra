# renovate-image-pins Specification

## Purpose

The shared Renovate preset `renovate/k8s.json` writes the digest of an image next to its tag in the manifests under `k8s/`, and reads the digest of a CloudNativePG image, so a tag that moves in a registry does not change a pull.

## Requirements

### Requirement: The Kubernetes managers pin the digest of an image
`renovate/k8s.json` SHALL set `pinDigests` for the managers `kubernetes`, `helm-values` and `argocd` with one package rule restricted by `matchCurrentValue` so only dependencies with a non-empty tag or version receive digest pins. A tag stays next to its digest, and untagged base images whose tag and digest live in `kustomization.yaml` remain untagged and unpinned in the manifest.

#### Scenario: A tagged manifest gets a digest pin
- **WHEN** a lookup dry run of Renovate (`RENOVATE_DRY_RUN=lookup renovate --platform=local`) runs on a manifest under `k8s/` with `image: nginx:1.25` and the rules of `renovate/k8s.json`
- **THEN** it plans one update of the type `pinDigest` for the dependency `nginx`, and the tag `1.25` stays

#### Scenario: An untagged manifest gets no digest pin
- **WHEN** a lookup dry run of Renovate (`RENOVATE_DRY_RUN=lookup renovate --platform=local`) runs on a manifest under `k8s/` with an untagged `image: docker.io/valkey/valkey` and the rules of `renovate/k8s.json`
- **THEN** it plans no update for `docker.io/valkey/valkey`

#### Scenario: The preset stays valid
- **WHEN** `renovate-config-validator --strict renovate/k8s.json` runs
- **THEN** it exits 0 and reports `Config validated successfully`

#### Scenario: Kustomize bases keep Deployment images untagged and unpinned
- **WHEN** `tests/test-renovate-presets.sh` runs
- **THEN** the preset and Deployment checks pass: `pinDigests` on `kubernetes` matches a tag and excludes empty `currentValue`, and every Deployment whose `kustomization.yaml` sets `images:` keeps its `image:` untagged and unpinned

### Requirement: The CloudNativePG manager reads a pinned digest
The custom manager of `renovate/k8s.json` for `spec.imageName` SHALL capture the digest of an image of the form `name:tag@sha256:<64 hex digits>` as `currentDigest`, and SHALL still read an image with no digest and leave a deeper `imageName` field alone.

#### Scenario: The pattern captures the digest
- **WHEN** `tests/test-renovate-presets.sh` runs
- **THEN** the case of the `imageName` pattern passes: a line with a digest gives `currentDigest`, a line without a digest gives none, and an `imageName` field at a deeper indent gives no match

#### Scenario: A pinned image plans no new pin
- **WHEN** a lookup dry run runs on a Cluster with `imageName: ghcr.io/cloudnative-pg/postgresql:18.6@sha256:<digest>` and the rules of `renovate/k8s.json`
- **THEN** the dependency reports the `currentDigest` of the file
