# Design

## Decisions

- **Add a table of the value that infra passes for each of the seven inputs of the called workflow, in the order of the workflow declaration.**: `git_show f1067fd` shows the seven inputs in that order, and `.github/workflows/ci.yml:161:with:` sets five of them, so a reader learns which value infra passes and which input it leaves empty.
- **Give the kube-linter-ignorefile row the path relative to the repository root, the written judgments of the accepted findings and the empty value.**: The deleted workflow file gives that description word for word, and `helm/README.md:96:holds the written judgments of the kube-linter scan of the K8s renders. Each` gives the form of the file.
- **Keep the sentence that the README of dan-petty/github-workflows gives the inputs, the outputs and the permissions, and add the table of the values that infra passes.**: `README.md:133:gives the inputs, the outputs and the permissions of each workflow.` states the pointer, and the external README keeps the full description of each input.
- **Give the group `process` instead of a `verify` command.**: No command of this repository checks a README table: `pyproject.toml:8:dependencies = []` holds no devops tool, `README.md:174:| Job | Command |` lists no docs job, and the private-data guard runs on the workstation because mise is NOT_IN_RUNNER.
- **Add no test of the README values.**: The test script of the issue is no file of the staged commit, and `openspec/changes/archive/2026-11-27-234-use-github-workflows/design.md:5:were tests of the values of a file, which devops-cli#7229 removed as a class` records that such tests went with the move.
- **Keep the change to `README.md` alone, so the commit type is docs and no version is released.**: `README.md` is the only file of the change, and no behavior that a consumer observes changes.

## Rejected alternatives

- **Add the row to the input table of the workflow in `README.md`, as the issue asks.**: The probe says "The path `.github/workflows/k8s-validate.yml` is no file of the staging commit. Commit f1067fd 2026-11-27 feat: call the workflows of github-workflows (#235) deleted or renamed it.", and `README.md:135:| Caller | Workflow | Check |` is the only table of the section.
- **Extend `tests/test-k8s-validate.sh` with the two cases of the refine block.**: The probe says "The path `tests/test-k8s-validate.sh` is no file of the staging commit. Commit f1067fd 2026-11-27 feat: call the workflows of github-workflows (#235) deleted or renamed it."
- **Put the kube-linter-ignorefile row last, after runs-on.**: The output of `git_show f1067fd` declares kube-linter-ignorefile between kube-linter-config and promtool-rules, so the table follows the declaration order and the row sits between those two rows.
- **Use alphabetical order in the table.**: The output of `git_show f1067fd` declares runs-on first and kustomize-roots second, so the declaration is not alphabetical.
- **Copy the workflow description of kube-linter-ignorefile word for word.**: The output of `git_show f1067fd` shows that description as a folded block of 3 lines, and the table keeps one line for each row.
- **Add a new test script and a CI job that keeps the table aligned with the workflow.**: `README.md:174:| Job | Command |` lists the jobs and no job reads `README.md`, and the workflow is a file of dan-petty/github-workflows, so the check would need a network read of another repository.
- **Rely on review only and add no check of the table.**: `openspec/changes/archive/2026-11-27-234-use-github-workflows/design.md:5:were tests of the values of a file, which devops-cli#7229 removed as a class` shows that a test of the values of a file is no check of this repository, so the group's process censuses the table instead.
- **Use `uv run devops ci docs` as the verify of the group.**: `pyproject.toml:8:dependencies = []` holds no devops tool and `README.md:174:| Job | Command |` lists no docs job, and a docs lint passes whether or not the row exists.

## Security

The change adds prose to the public `README.md` only: it names the ignore files of the accepted scanner findings and one Prometheus rule file, and it writes no secret, no token, no host and no address. A person must confirm that each added row names no real domain, host, private address, device path or token, and that the kube-linter-ignorefile row states the input as the README of dan-petty/github-workflows does. The private-data guard fails the change if the rule breaks: `mise exec -- tests/test-private-data-scan.sh` and `mise exec -- scripts/private-data-scan.sh dir .`.
