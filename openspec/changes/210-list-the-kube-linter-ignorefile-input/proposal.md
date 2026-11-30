# Proposal

## Why

The issue #210 reports that the section Call the reusable workflows of `README.md` names no input of the workflow that the job k8s-validate calls, so a caller does not learn that the input kube-linter-ignorefile exists or which file it expects; `.github/workflows/ci.yml:198:kube-linter-ignorefile: helm/.kubelinterignore.yaml` gives the file and `helm/README.md:98:The K8s job of CI gives the file to the input` names the input in another document.

## What Changes

- Add to `README.md`, section Call the reusable workflows, a table of the value that infra passes for each input of the called workflow, with one row for each of the seven inputs in the order of the workflow declaration.
- Give the kube-linter-ignorefile row the path relative to the repository root, the written judgments of the findings that the owner accepted, and the empty value that gives no ignore file.
- Give the runs-on and kube-linter-config rows the empty value that selects the GitHub-hosted runner ubuntu-26.04 and the shared kube-linter config of the workflow.
- Give the kustomize-roots, helm-charts, promtool-rules and trivy-ignorefile rows the folders and files that the K8s job passes to the workflow.
- Skip the spec delta: the change edits one Markdown document and alters no behavior that a consumer observes.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- Documents: `README.md`

## Feasibility

- The probe answered, word for word: "The path `.github/workflows/k8s-validate.yml` is no file of the staging commit. Commit f1067fd 2026-11-27 feat: call the workflows of github-workflows (#235) deleted or renamed it." and "The path `tests/test-k8s-validate.sh` is no file of the staging commit. Commit f1067fd 2026-11-27 feat: call the workflows of github-workflows (#235) deleted or renamed it." so the workflow, its README input table and the test script that the issue cites are no files of the staged commit.
- `git_show f1067fd` on `.github/workflows/k8s-validate.yml` shows the 155 lines that #235 deleted: the block `on.workflow_call.inputs` holds seven inputs, runs-on, kustomize-roots, helm-charts, kube-linter-config, kube-linter-ignorefile, promtool-rules and trivy-ignorefile, and the description of kube-linter-ignorefile reads "The kube-linter ignore file of the caller, relative to the repository root, which holds the written judgments of the findings that the owner accepted. Empty gives no ignore file." The count of the set is 7.
- `read_file README.md` lines 128 to 139 shows the section Call the reusable workflows with `README.md:128:## Call the reusable workflows`, `README.md:133:gives the inputs, the outputs and the permissions of each workflow.` and `README.md:135:| Caller | Workflow | Check |`; the section holds the caller table and no input table, so the table with a row for each input is no file of the staged commit.
- `read_file .github/workflows/ci.yml` lines 150 to 199 shows the call at `.github/workflows/ci.yml:160:uses: dan-petty/github-workflows/.github/workflows/k8s-validate.yml@7b87b8c4e7a638fa1f3cd69903e720fdd487728a # v0.2.0` with the key `.github/workflows/ci.yml:161:with:` and five keys: `.github/workflows/ci.yml:162:kustomize-roots: |`, `.github/workflows/ci.yml:175:helm-charts: |`, `.github/workflows/ci.yml:196:promtool-rules: |`, `.github/workflows/ci.yml:198:kube-linter-ignorefile: helm/.kubelinterignore.yaml` and `.github/workflows/ci.yml:199:trivy-ignorefile: helm/.trivyignore.yaml`.
- The workflow that infra calls is a file of dan-petty/github-workflows at the pin 7b87b8c4e7a638fa1f3cd69903e720fdd487728a (v0.2.0), so no tool of this run reads its input list at the pin; the list at the pin is unverified, and the second step of the group's process censuses it and stops when it differs. Each of the seven members is allowlisted with a row and a reason: runs-on and kube-linter-config with the empty value that selects the default, and the five names of the `with:` block with the value that infra passes.
- `helm/README.md:96:holds the written judgments of the kube-linter scan of the K8s renders. Each` and `helm/README.md:98:The K8s job of CI gives the file to the input` show the form of the ignore file and the value that the K8s job gives it.
- `search_code kube-linter-ignorefile` gave three hits, in `.github/workflows/ci.yml`, `helm/README.md` and the design of the archived change #234, and no hit in `README.md`, so the README never names the input before this change.
- `openspec/changes/archive/2026-11-27-234-use-github-workflows/design.md:4:The workflow takes each input that` records the five inputs that the call gives and the shared kube-linter config that the workflow checks out, which is why the kube-linter-config row gives the empty value.
- `find_issues k8s-validate README input` lists #210, #206, #174, #169, #199 and #166; #206 asks for a proof of the runs-on input on a runner, #169 changes the Tools section of `README.md`, and no open item changes the section Call the reusable workflows.
- The plan answers the review findings: the item of `what_changes` that gives the four other rows names no path, so no path of the plan sits outside `changes`, and `criteria` is empty because the issue body heads its list `## Acceptance`, which is not the heading `## Acceptance criteria`; group 1 still delivers a row for each of the seven inputs.
- The group gives `process` in place of a `verify` command, because no command of this repository checks a README table: `pyproject.toml:8:dependencies = []` and `README.md:174:| Job | Command |` list no docs check, and the earlier verify proved only that one word is absent.
- The plan calls no function whose arguments need a checkout of a repository, a client of a service or a network.
- The group introduces no verify program; its process runs `git grep`, the image tool git, and `mise exec -- tests/test-private-data-scan.sh` and `mise exec -- scripts/private-data-scan.sh dir .` on the workstation, because mise is NOT_IN_RUNNER. The pod runs git grep with a read-only root and no capability. A manual step that fails is the class test (repair); a tool that is missing is the class ci_infra (retry).
- The first check against the real system is the first process step: `git grep -n "kube-linter-ignorefile" README.md` must print the new row between the kube-linter-config row and the promtool-rules row, and `mise exec -- scripts/private-data-scan.sh dir .` must exit 0.
- `README.md` is a file of the staging commit, as the probe says, word for word: "The path `README.md` is a file of the staging commit."

## Existing Tool Considered

The README of dan-petty/github-workflows documents each input and each output of the reusable workflows, and `helm/README.md` gives the form of the kube-linter ignore file; the change builds no code, so it costs no tokens and no elapsed time.

## Dependencies

None.
