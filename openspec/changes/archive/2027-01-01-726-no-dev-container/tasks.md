# Tasks

## 1. The section "Tools"

Kind: documents. Changes: `README.md`.

- [x] 1.1 Say that the repository has no dev container, and give the `podman run` command as the way to run a check locally
  - Verification: `$ podman run --rm -v "$PWD":/w -w /w ghcr.io/dan-petty/devtools:<tag> bash tests/test-k8s-bases.sh`

## 2. Archive the change

- [x] 2.1 Archive the change in the last commit of the pull request
  - Verification: `$ ls openspec/changes/archive | grep -- -726-no-dev-container`
