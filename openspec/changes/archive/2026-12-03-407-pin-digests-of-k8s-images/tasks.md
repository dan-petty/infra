# Tasks

## 1. Capture the digest of a CloudNativePG image

Kind: behavior.

- [x] 1.1 Add the case of the `imageName` pattern to `tests/test-renovate-presets.sh`
  - Verification: `$ tests/test-renovate-presets.sh` fails on this case before task 1.2
- [x] 1.2 Add the optional group `currentDigest` to the pattern of the custom manager in `renovate/k8s.json`
  - Verification: `$ tests/test-renovate-presets.sh`

## 2. Pin the digest of an image in the Kubernetes manifests

Kind: manifest.

- [x] 2.1 Add the package rule with `pinDigests: true` for the managers `kubernetes`, `helm-values` and `argocd` to `renovate/k8s.json`
  - Verification: `$ renovate-config-validator --strict renovate/k8s.json`, and a lookup dry run on a manifest with `image: nginx:1.25` plans one `pinDigest` update
- [x] 2.2 Describe both changes in `renovate/README.md`
  - Verification: `$ uv run devops ci docs` passes

## Workflow follow-up

- The exclusion of `ghcr.io/cloudnative-pg/postgresql` in the Renovate config of dan-petty/homelab: dan-petty/homelab#838, after this change is on `main`.
