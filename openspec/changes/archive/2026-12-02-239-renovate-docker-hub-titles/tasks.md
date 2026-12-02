# Tasks

## 1. Preset rule

- [x] 1.1 Add the cases of the Docker Hub image and of the registry-host image to `tests/test-renovate-presets.sh`. The first case fails before the rule.
  - Verification: `$ mise exec -- tests/test-renovate-presets.sh 2`
- [x] 1.2 Add the package rule of the Docker Hub image topic to `renovate/base.json`.
  - Verification: `$ mise exec -- tests/test-renovate-presets.sh 2`

## 2. Documents

- [x] 2.1 Describe the rule in `renovate/README.md` and update the spec `renovate-titles`.
  - Verification: `$ openspec validate --specs --strict`
