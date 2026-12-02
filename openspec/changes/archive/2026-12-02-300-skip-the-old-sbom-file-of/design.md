# Design

## Decisions

- **Put the skip annotation in the metadata annotations of Deployment `crawl4ai`.**: Trivy Operator reads the annotation of the workload object that it scans, and the base keeps its workload annotation at `k8s/bases/crawl4ai/deployment.yaml:11:annotations:`.
- **Set the value to tmp/project/sbom/sbom.cdx.json, with no leading slash.**: The scan of the issue uses this value and reports 1 Critical and 6 High findings, against 24 Critical and 149 High with no skip. Trivy removes the leading slash of a skip path, so the form with a slash matches the same file.
- **Give the image-internal value in the task texts as plain text, with no repository path.**: `probes` says "The path `tmp/project/sbom/sbom.cdx.json` is no file of the staging commit.", so the value names a file inside the image and no path of this repository.
- **Name the render command, the three checks and the changed file `k8s/bases/crawl4ai/deployment.yaml` in the scenario.**: The job `K8s run` renders `k8s/tests/crawl4ai` and runs kubeconform, kube-linter and `trivy config`, and the README of the repository names these commands.
- **Prove the manifest with the render and the checks, and write no test that reads the manifest value.**: The repository keeps no test that pins a manifest value to a literal, and the render with `grep` shows the annotation.
- **Add the requirement to the existing capability `k8s-research-bases`.**: Its purpose names the shared bases under `k8s/bases/`, and its spec already checks the render at `openspec/specs/k8s-research-bases/spec.md:13:kustomize build`.
- **Keep the annotation ignore-check.kube-linter.io/no-rolling-update-strategy on the Deployment.**: The Recreate strategy is deliberate for the memory of Chromium, and the annotation records that judgment at `k8s/bases/crawl4ai/deployment.yaml:12:ignore-check.kube-linter.io/no-rolling-update-strategy: >-`.
- **Leave the read of the VulnerabilityReport to a person after the sync and the next scan.**: This repository holds no cluster, so no command of the plan reads the report, and the issue body holds no list under a heading Acceptance criteria, so `criteria` is empty.
- **Document the annotation and the person's report read in `k8s/bases/crawl4ai/README.md`.**: The base README names the consumers at `k8s/bases/crawl4ai/README.md:9:## Consumers`, and a consumer that runs Trivy Operator needs the reason for the skipped file.
- **Leave the upstream image unchanged.**: The base consumes the pinned image at `k8s/bases/crawl4ai/kustomization.yaml:13:- name: docker.io/unclecode/crawl4ai`, and this repository cannot change the content of that image.
- **Change only the Deployment and the base README, and keep the other files of the base unchanged.**: no open pull request changes a file of the base `k8s/bases/crawl4ai/`.

## Rejected alternatives

- **Put the annotation on the pod template instead of the Deployment metadata.**: The operator reads the workload object, and the base keeps its workload annotation at `k8s/bases/crawl4ai/deployment.yaml:11:annotations:`, so a pod-template key would not reach the scan job.
- **Use the absolute path /tmp/project/sbom/sbom.cdx.json as the value.**: Trivy accepts it and matches the same file, so it gives no gain; the scan of the issue proved the relative value.
- **Write a test that reads `k8s/bases/crawl4ai/deployment.yaml` and asserts the annotation.**: A test that pins a value to a literal repeats the manifest; the job `K8s run` renders `k8s/tests/crawl4ai` and checks it with kubeconform, kube-linter and trivy config.
- **Change the Crawl4AI image build to drop the folder sbom/.**: The Dockerfile belongs to upstream Crawl4AI, and this repository only consumes the pinned image at `k8s/bases/crawl4ai/kustomization.yaml:13:- name: docker.io/unclecode/crawl4ai`.
- **Add an entry to `helm/.trivyignore.yaml` instead of the annotation.**: `helm/.trivyignore.yaml:1:# The written judgments of the trivy config scan of the K8s renders of infra (README.md, "Checks"):` shows that the file holds the judgments of the `trivy config` scan only, and the false findings come from the image scan of Trivy Operator.
- **Add a new capability for the annotation.**: The capability `k8s-research-bases` holds the purpose at `openspec/specs/k8s-research-bases/spec.md:5:Shared Kubernetes Kustomize bases`, so a new capability would repeat it.

## Security

The change edits one manifest under `k8s/`. No trust boundary moves: the pod keeps its read-only root file system, its dropped capabilities, its non-root user and its single-type NetworkPolicies. The skip-files annotation narrows what Trivy reads, so a person must confirm that it hides only the stale SBOM file inside the image and no finding of the running image, and that the report keeps the finding of PyJWT 2.10.1. The render through kubeconform, kube-linter and trivy config fails when the rendered Deployment stops passing one of those checks.
