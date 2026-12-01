# Proposal

## Why

The image unclecode/crawl4ai:0.9.6 holds the stale file /tmp/project/sbom/sbom.cdx.json. That file names crawl4ai 0.7.8, and the image runs 0.9.6. Trivy reads the file and reports findings for the old version. Trivy Operator shows 24 Critical and 149 High findings for Deployment crawl4ai. A scan with --skip-files tmp/project/sbom/sbom.cdx.json shows 1 Critical and 6 High. Issue #300 asks the base to set the skip-files annotation, so the VulnerabilityReport shows the true findings.

## What Changes

- Add the annotation `trivy-operator.aquasecurity.github.io/skip-files`, with the value tmp/project/sbom/sbom.cdx.json, to the metadata annotations of Deployment `crawl4ai` in `k8s/bases/crawl4ai/deployment.yaml`.
- Keep the annotation `ignore-check.kube-linter.io/no-rolling-update-strategy` on the Deployment, because the Recreate strategy needs it.
- Document the annotation, the stale SBOM file of the image and the person's read of the VulnerabilityReport in `k8s/bases/crawl4ai/README.md`.
- Add one requirement to the existing capability `k8s-research-bases`, because its purpose names the shared Crawl4AI base.
- Name the validator command `uv run devops ci --check --only k8s` and the changed Deployment in each scenario of the delta.
- Prove the rendered Deployment with the manual run of `kustomize build`, `kubeconform -strict`, `kube-linter lint` and `trivy config`; the repository writes no test that reads a manifest value.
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

- Each scenario of the delta names the changed manifest `k8s/bases/crawl4ai/deployment.yaml` in a code span and names a command, `uv run devops ci --check --only k8s` or `kubectl -n research get vulnerabilityreports.aquasecurity.github.io -o yaml`, so each scenario carries its own proof and needs no behavior group.
- `probes` says "The path `k8s/bases/crawl4ai/deployment.yaml` is a file of the staging commit.", so the Deployment that the change edits exists at the staged commit.
- `probes` says "The path `tmp/project/sbom/sbom.cdx.json` is no file of the staging commit. No commit in the history deleted or renamed it.", so that value names a file inside the container image and no path of this repository; the tasks give it as plain text.
- `probes` says "The path `pkg/plugins/trivy/jobspec.go` is no file of the staging commit." and "The path `metadata.annotations` is no file of the staging commit.", because they name a file of trivy-operator and a YAML key; the plan cites them only as the reason for the annotation.
- `read_file` of `k8s/bases/crawl4ai/deployment.yaml` shows `k8s/bases/crawl4ai/deployment.yaml:11:annotations:` and `k8s/bases/crawl4ai/deployment.yaml:12:ignore-check.kube-linter.io/no-rolling-update-strategy: >-`, so the new key goes into the metadata annotations of the Deployment and the old key stays.
- `search_code` for `skip-files` answered "No match.", so no file of the staged commit carries the annotation yet and the change adds it.
- `read_file` of `k8s/bases/crawl4ai/kustomization.yaml` shows `k8s/bases/crawl4ai/kustomization.yaml:13:- name: docker.io/unclecode/crawl4ai` and `k8s/bases/crawl4ai/kustomization.yaml:14:newTag: 0.9.6@sha256:4603d7c4d69769673dfa1214fa9abbcac2a874d4d9af07d784782af528b65c68`, the digest of the image of the scan of the issue.
- `read_file` of `k8s/tests/crawl4ai/kustomization.yaml` shows `k8s/tests/crawl4ai/kustomization.yaml:6:- ../../bases/crawl4ai` with no patch, so the render of that test overlay keeps the new annotation, and no group changes that overlay.
- `read_file` of `README.md` shows `README.md:185:To run a job locally, run its command from the repository root.`, `README.md:186:scripts/k8s-validate.sh` and the row `README.md:193:| K8s run |`, so the job `K8s run` is the check that proves the render.
- `read_file` of `mise.toml` shows `mise.toml:13:kube-linter = "0.8.3"`, `mise.toml:14:kubeconform = "0.8.0"`, `mise.toml:15:kustomize = "5.8.3"` and `mise.toml:21:trivy = "0.76.2"`, and trivy 0.76.2 is the version of the scan of the issue.
- `read_file` of `openspec/specs/k8s-research-bases/spec.md` shows the render check at `openspec/specs/k8s-research-bases/spec.md:13:kustomize build` and the two requirement names, so the new requirement goes into `added` with a name that neither requirement holds.
- `read_file` of `k8s/bases/crawl4ai/README.md` shows `k8s/bases/crawl4ai/README.md:9:## Consumers` and the input table at `k8s/bases/crawl4ai/README.md:25:| Input | Needed | Content |`, so the document group adds its section after that table.
- `find_issues` for `crawl4ai trivy skip-files` lists only #300, so no open item changes `k8s/bases/crawl4ai/deployment.yaml` and `dependencies` is empty.
- `read_file` of `pyproject.toml` shows `pyproject.toml:8:dependencies = []` and `pyproject.toml:24:package = false`, so the repository installs no Python package of its own and the plan adds no behavior group and no Python test.
- Runner capability of the process of group 1: `kustomize` is `NOT_IN_RUNNER` with the reason "No check, hook, test or job of the gate runs it.", and `mise` is no tool of the runner image, so a person runs that process on a workstation after `mise install --locked`; the runner holds `kubeconform`, `kube-linter`, `trivy` and `kubectl`.
- Failure classes of the process of group 1: a render error of kustomize, a schema error of kubeconform, a kube-linter finding, a trivy finding of HIGH or CRITICAL severity, a missing tool and a network failure of `mise install --locked` each stop a step with a non-zero status.
- Runner capability of `uv run devops ci docs`: `uv`, `devops` and the Markdown lint tool `rumdl` are tools of the runner image, so the default pod runs it with no extra pod setting; its failure class is a status other than 0 on a document that the check refuses.
- Preconditions: the commands of the plan need a checkout of the repository, and `mise install --locked` needs a network; the plan calls no function whose arguments need a checkout, a client or a network.
- First checks against the real system: `mise install --locked`, `out=$(mktemp -d)`, `mise exec -- kustomize build k8s/tests/crawl4ai -o "$out"`, `mise exec -- kubeconform -strict -summary "$out"`, `mise exec -- kube-linter lint "$out"`, `mise exec -- trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile helm/.trivyignore.yaml "$out"` and `uv run devops ci docs`.
- `kubectl` is a tool of the runner image, so the live check of the third scenario names a real command; the step pod holds no cluster token, so a person runs it against the consumer cluster after the sync.
- The issue body holds the heading `### Acceptance` with prose and no list under a heading `Acceptance criteria` before the refine block, so `criteria` is empty and the report read stays a person step.
- The refine block chose the Deployment metadata annotations, the relative value, no test file and no upstream change; the plan carries each choice into `decisions` and each rejected option into `rejected`.

## Existing Tool Considered

Trivy Operator (https://github.com/aquasecurity/trivy-operator), Apache-2.0, is in use. The alternatives check of the issue records it as maintained, with last activity 2026-11-23. Its skip-files workload annotation passes the value to the skip-files flag of Trivy. The change adds one manifest key and builds no code.

## Dependencies

None.
