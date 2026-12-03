# Proposal: #407

## Why

The preset `renovate/k8s.json` sets no `pinDigests` for the managers `kubernetes`, `helm-values` and `argocd`, and `renovate/base.json` sets it only for `github-actions` and `dockerfile`. Renovate writes no digest next to the tag of an image in a manifest or in Helm values, and a registry can move a tag (#407, moved from dan-petty/devops-cli#7439).

The custom manager of `renovate/k8s.json` for the `spec.imageName` image of a CloudNativePG Cluster captures no `currentDigest`. A Cluster that already carries `@sha256:` then looks unpinned to Renovate, so a consumer that sets `pinDigests` for it gets a pin update for a pin that exists (dan-petty/homelab#838). Both changes edit the same file, so one pull request carries them.

## What Changes

- One package rule in `renovate/k8s.json` sets `pinDigests: true` for the managers `kubernetes`, `helm-values` and `argocd`.
- The pattern of the custom manager reads `(?:@(?<currentDigest>sha256:[a-f0-9]{64}))?` after the tag.
- A case of `tests/test-renovate-presets.sh` runs the pattern on a line with a digest, on a line without one, and on a deeper `imageName` field. It reads no setting and compares none to its value.
- `renovate/README.md` describes both changes.
- The new capability `renovate-image-pins` holds the requirements.
- The change fits one pull request. The second part of dan-petty/homelab#838, the removal of the exclusion of `ghcr.io/cloudnative-pg/postgresql` in the config of dan-petty/homelab, is another repository and follows when this change is on `main`: the preset is not pinned to a version.

## Impact

- Each repository that extends `renovate/k8s` gets digest pins for a tagged image in its manifests. In this repository the only tagged `image:` lines under `k8s/` are fixtures in `k8s/tests/service-repos/services/example.yaml`, so few pull requests follow here. The real images have no tag in the manifest and pin a digest in the `newTag` of a kustomization.
- A Cluster of CloudNativePG with a pinned digest reports that digest to Renovate.

## Feasibility

- `renovate-config-validator --strict renovate/k8s.json` (Renovate 45.12.1) reports `Config validated successfully`.
- A lookup dry run of Renovate 45.12.1 (`renovate --platform=local`) on a manifest with `image: nginx:1.25` and the old `renovate/k8s.json` plans no `pinDigest`. With the new file it plans one `pinDigest` update for `nginx` with the tag `1.25`.
- The same dry run on a Cluster with `imageName: ghcr.io/cloudnative-pg/postgresql:18.6@sha256:<digest>` reports no `currentDigest` with the old file, and the digest of the file with the new file.
- `tests/test-renovate-presets.sh` fails on the case of the `imageName` pattern before the pattern change (13 of 14 cases pass), and passes 14 of 14 after it.

## Existing Tool Considered

Renovate (AGPL-3.0, maintained) covers both needs: the option `pinDigests` and the group `currentDigest` of a regex manager. The test uses `jq`, which the other cases of the file already use. The change builds no code and deletes no internal code.
