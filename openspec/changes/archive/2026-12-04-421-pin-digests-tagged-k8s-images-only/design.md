# Design

## Decisions

- **Filter `pinDigests` with `"matchCurrentValue": "/.+/"` in `renovate/k8s.json`.** In Renovate's `CurrentValueMatcher`, any `matchCurrentValue` pattern returns `false` when `currentValue` is missing or empty, and matches `/.+/` when a tag or version is present. Keeping `pinDigests` unset on untagged images causes Renovate's `kubernetes` manager to skip them (`invalid-value`) without suppressing tagged images or Helm/Argo CD pins.
- **Revert `k8s/bases/browser/deployment.yaml` alongside the preset fix.** Leaving `@sha256:` without a tag on `deployment.yaml` would keep `currentDigest` populated and invite further `:latest` digest updates, contradicting the file comment and `kustomization.yaml`.

## Rejected alternatives

- **Add `# yamllint disable-line rule:line-length` or merge PR #409.** That would write `:latest` digests into `deployment.yaml` files that explicitly defer tag and digest selection to `kustomization.yaml` (and mismatch `searxng` and `valkey` tags).
- **Per-repo `matchFileNames` exclusions in `.github/renovate.json`.** Every consumer of `renovate/k8s.json` with untagged Kustomize bases or system-upgrade Plans shares this issue, so fixing it in the shared preset covers all consumers uniformly.
