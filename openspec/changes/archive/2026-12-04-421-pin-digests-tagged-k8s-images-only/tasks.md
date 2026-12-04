# Tasks

## 1. Restrict digest pinning to tagged images

Kind: behavior.

- [x] 1.1 Add preset and Deployment checks for untagged base images to `tests/test-renovate-presets.sh`
  - Verification: `$ tests/test-renovate-presets.sh` fails on both cases before tasks 1.2 and 1.3
- [x] 1.2 Add `matchCurrentValue` (`/.+/`) to the `pinDigests` rule in `renovate/k8s.json`
  - Verification: `$ tests/test-renovate-presets.sh` and `$ renovate-config-validator --strict renovate/k8s.json`
- [x] 1.3 Revert the `:latest` digest pins in `k8s/bases/browser/deployment.yaml`
  - Verification: `$ tests/test-renovate-presets.sh` and `$ kustomize build k8s/tests/browser`
- [x] 1.4 Describe the tag restriction in `renovate/README.md`
  - Verification: `$ tests/test-private-data-scan.sh`
