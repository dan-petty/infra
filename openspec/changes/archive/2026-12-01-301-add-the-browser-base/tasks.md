# Tasks

## 1. The base installs one release and passes the checks

Kind: behavior.

- [x] 1.1 Add `tests/test-browser-base.sh`, which fails with no base
  - Verification: `$ mise exec -- tests/test-browser-base.sh` exits 0
- [x] 1.2 Add `k8s/bases/browser/` and `k8s/tests/browser/`
  - Verification: `$ mise exec -- kustomize build k8s/tests/browser` exits 0

## 2. CI, Renovate and documents

Kind: other.

- [x] 2.1 Add the test overlay and the test to `.github/workflows/ci.yml`, and the group `playwright` to `.github/renovate.json`
  - Verification: `$ mise exec -- actionlint` exits 0
  - Verification: `$ .venv/bin/zizmor --offline .github/` exits 0
- [x] 2.2 Add the README of the base, its row in `k8s/bases/README.md` and the command in `README.md`
  - Verification: `$ mise exec -- scripts/private-data-scan.sh dir .` exits 0

## Workflow follow-up

- The overlay, the Secret and the client policies of the cluster are items of dan-petty/homelab.
- The client of devops-cli and the removal of Crawl4AI are items of dan-petty/devops-cli.
- Pending a person: see the first Renovate pull request of the group `playwright` hold the image and the lock.
