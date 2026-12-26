# Tasks

## 1. Delete the requirements that no file of infra meets

Kind: documents. Changes: `openspec/specs/`, `openspec/changes/`, `README.md`.

- [x] 1.1 Retire the 6 capabilities of the moved parts, and keep only the requirements that a file of infra meets in `k8s-research-bases`, `renovate-image-pins` and `renovate-titles`.
  - Verification: `$ git grep -nE 'crawl4ai|test-renovate-presets|test-tf-github|pr-title-caller|renovate/(base|k8s)\.json|tf/github/' -- openspec/specs` prints nothing
- [x] 1.2 Delete the folders of the closed issues #169 and #239.
  - Verification: `$ git ls-files openspec/changes/169-use-one-mise-data-folder-for openspec/changes/239-keep-renovate-titles-of-docker-hub` prints nothing
- [x] 1.3 Correct the scopes of the title check and the link of the preset in `README.md`.
  - Verification: `$ grep -c 'input .scopes. of the caller' README.md` prints `0`
