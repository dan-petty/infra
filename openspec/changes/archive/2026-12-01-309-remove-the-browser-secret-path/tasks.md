# Tasks

## 1. The server needs no Secret

Kind: other.

- [x] 1.1 Remove `--path`, the Secret reference and the discard of stdout from the Deployment
  - Verification: `$ mise exec -- kustomize build k8s/tests/browser` exits 0
  - Verification: `$ mise exec -- tests/test-browser-base.sh` exits 0
- [x] 1.2 Correct the README and the comments of the base
  - Verification: `$ mise exec -- scripts/private-data-scan.sh dir .` exits 0

## Workflow follow-up

- dan-petty/homelab#749 deploys the base with no Secret.
- The client of devops-cli refuses a final URL that is not public, and its live check probes the loopback access of a page.
