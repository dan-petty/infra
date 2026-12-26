# Proposal: #667

## Why

infra gave its OpenTofu root and its Renovate presets to other repositories in #477, but it kept their specifications (#667). An agent that plans a change in infra reads requirements that no file of the repository can meet.

## What Changes

- 6 capabilities are gone, because no file of infra meets a requirement of them: `pr-title-scopes`, `renovate-copier`, `renovate-opentofu-version`, `renovate-rebase`, `renovate-schedule` and `tf-github-root`.
- `renovate-titles` keeps the requirement on the `Releases` table of `README.md`. `renovate-image-pins` keeps the rule that `tests/test-k8s-bases.sh` checks. The `Purpose` of each names only what stays.
- `k8s-research-bases` has no requirement on Crawl4AI. #477 deleted this base too.
- `README.md` names no list of scopes for the title check, and links the preset in dan-petty/github-workflows.
- The folders of #169 and #239 in `openspec/changes/` are gone. #169 is closed as not planned. The work of #239 has its own archived change.
- The change fits one pull request.

## Capabilities

### Modified Capabilities

- `k8s-research-bases`, `renovate-image-pins` and `renovate-titles`: only the requirements that a file of infra meets.

### Removed Capabilities

- `pr-title-scopes`, `renovate-copier`, `renovate-opentofu-version`, `renovate-rebase`, `renovate-schedule` and `tf-github-root`.

## Impact

- No template, workflow or check changes, so a consumer sees no difference.

## Feasibility

- These paths do not exist on main at 50645e9: `tf/github/`, `tests/test-tf-github-root.sh`, `tests/test-tf-github-resources.sh`, `tests/test-renovate-presets.sh`, `.github/workflows/pr-title-caller.yml`, `k8s/bases/crawl4ai/` and `k8s/tests/crawl4ai/`. The commit of #479 deleted each of them.
- `jq -c keys renovate/base.json renovate/k8s.json` prints `["$schema","description","extends"]` for each file, so neither holds a rule.
- `.github/workflows/pr-title.yml` passes no `scopes`. The workflow `pr-title.yml` of dan-petty/github-workflows at its pin has the inputs `runs-on` and `container` only.
- `git tag --contains ec1ea38` starts with v0.36.3: that release holds the first update of a base image with the prefix `fix(deps):` (#440).

## Existing Tool Considered

OpenSpec retires a capability with `retire_capabilities: true`. This change builds no code.
