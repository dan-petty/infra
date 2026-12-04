# Proposal: #421

## Why

After #408 set `pinDigests: true` for `kubernetes`, `helm-values` and `argocd` in `renovate/k8s.json`, Renovate treated untagged `image:` fields in Kustomize bases and components as `:latest` and planned `pinDigest` updates on `deployment.yaml` files whose tag and digest live in `images:` of `kustomization.yaml` (#421). PR #410 merged `:latest` digest pins into `k8s/bases/browser/deployment.yaml`, and PR #409 proposed `:latest` digest pins for five bases and components, failing `yamllint --strict` (>120 characters) on `cloudflared` and `valkey-exporter` and conflicting with the pinned tags of `searxng` and `valkey`.

## What Changes

- Add `"matchCurrentValue": "/.+/"` to the `pinDigests` package rule of `renovate/k8s.json` so only dependencies with a tag or version (`currentValue`) receive digest pins.
- Revert the `:latest` digest pins in `k8s/bases/browser/deployment.yaml` so `k8s/bases/browser/kustomization.yaml` remains the single owner of its tag and digest.
- Add checks to `tests/test-renovate-presets.sh` verifying that `pinDigests` on `kubernetes` excludes empty `currentValue` and that every Deployment whose `kustomization.yaml` sets `images:` keeps `image:` untagged and unpinned.
- Update `renovate/README.md` and the `renovate-image-pins` spec.
- The change fits one pull request.

## Feasibility

- `renovate-config-validator --strict` (Renovate 45.12.1) validates the updated `renovate/k8s.json`.
- A lookup dry run of Renovate 45.12.1 (`RENOVATE_DRY_RUN=lookup renovate --platform=local`) skips `image: docker.io/valkey/valkey` (`skipReason: invalid-value`, 0 updates) while planning `pinDigest` for `image: nginx:1.25`.
- `tests/test-renovate-presets.sh` fails before the fix (14 of 16 cases pass) and passes after (16 of 16 cases pass).

## Existing Tool Considered

Renovate (AGPL-3.0, maintained) supports `matchCurrentValue` on package rules to skip dependencies with missing or empty `currentValue`. The test uses `jq` and `yq`, both present in the devtools image. No new tool or code is built, and no internal code is deleted.
