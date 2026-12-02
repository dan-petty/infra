# Proposal

## Why

The image unclecode/crawl4ai:0.9.6 holds the stale file /tmp/project/sbom/sbom.cdx.json. That file names crawl4ai 0.7.8, and the image runs 0.9.6. Trivy reads the file and reports findings for the old version. Trivy Operator shows 24 Critical and 149 High findings for Deployment crawl4ai. A scan with --skip-files tmp/project/sbom/sbom.cdx.json shows 1 Critical and 6 High. Issue #300 asks the base to set the skip-files annotation, so the VulnerabilityReport shows the true findings.

## What Changes

- Add the annotation `trivy-operator.aquasecurity.github.io/skip-files`, with the value tmp/project/sbom/sbom.cdx.json, to the metadata annotations of Deployment `crawl4ai` in `k8s/bases/crawl4ai/deployment.yaml`.
- Keep the annotation `ignore-check.kube-linter.io/no-rolling-update-strategy` on the Deployment, because the Recreate strategy needs it.
- Document the annotation, the stale SBOM file of the image and the person's read of the VulnerabilityReport in `k8s/bases/crawl4ai/README.md`.
- Add one requirement to the existing capability `k8s-research-bases`, because its purpose names the shared Crawl4AI base.
- Name the render command and the three checks of the job `K8s run`, and the changed Deployment, in the scenario of the delta.
- Prove the rendered Deployment with `kustomize build`, `kubeconform -strict`, `kube-linter lint` and `trivy config`; the repository writes no test that reads a manifest value.
- Leave the read of the VulnerabilityReport of Deployment `crawl4ai` to a person after the sync and the next scan.
- Leave the upstream image unchanged, because this repository consumes the pinned image and cannot change its content.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `k8s-research-bases`: The Crawl4AI base skips the stale SBOM file in Trivy scans

## Impact

- Code: `k8s/bases/crawl4ai/deployment.yaml`
- Documents: `k8s/bases/crawl4ai/README.md`

## Feasibility

- Trivy Operator source (`pkg/plugins/trivy/plugin.go`) reads the annotation `trivy-operator.aquasecurity.github.io/skip-files` of the scanned workload and passes it, unchanged, as the variable `TRIVY_SKIP_FILES` to the scan job. Its documented example value is `/src/Gemfile.lock,/examplebinary`.
- Trivy source (`pkg/fanal/utils/utils.go`, `CleanSkipPaths` and `SkipPath`) removes each leading slash of a skip path and of each image file path before the match, so the value tmp/project/sbom/sbom.cdx.json and the value /tmp/project/sbom/sbom.cdx.json match the same file. The value of the change is the form of the scan in the issue, which gave 1 Critical and 6 High findings against 24 Critical and 149 High with no skip.
- `k8s/bases/crawl4ai/deployment.yaml` holds the metadata annotation `ignore-check.kube-linter.io/no-rolling-update-strategy`, and no file of the repository holds `skip-files`, so the change adds one key and keeps the old one.
- `k8s/tests/crawl4ai/kustomization.yaml` takes the base with no patch, so the render of that overlay keeps the new annotation.
- The job `K8s run` of `ci.yml` renders each root of `k8s/tests/` and runs kubeconform, kube-linter and `trivy config` on the result ("Checks" of `README.md`). The tools come from the devtools image ("Tools" of `README.md`), and a local run uses the same commands on `PATH`.
- The repository tests no manifest value, so the proof of the annotation is the command `grep` on the render, which prints no line before the change and one line after it.
- The issue body holds no list under the heading Acceptance, so `criteria` is empty. The read of the VulnerabilityReport of the consumer cluster is a person step after the sync and the next scan, because this repository holds no cluster and the pod of the build holds no cluster token.

## Existing Tool Considered

Trivy Operator (https://github.com/aquasecurity/trivy-operator), Apache-2.0, is in use. The alternatives check of the issue records it as maintained, with last activity 2026-11-23. Its skip-files workload annotation passes the value to the skip-files flag of Trivy. The change adds one manifest key and builds no code.

## Dependencies

None.
