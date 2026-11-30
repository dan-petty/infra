# Proposal: pass the title scopes in the PR title caller

## Why
#283: the release `v0.4.0` of dan-petty/github-workflows gives its reusable workflow `pr-title.yml` the required input `scopes`. `.github/workflows/pr-title-caller.yml` passes no input. With the pin of `v0.4.0`, the workflow does not start, the required check `PR title / Semantic PR title` never reports, and the Renovate update of dan-petty/github-workflows cannot merge.

## What Changes
- `pr-title-caller.yml` pins `pr-title.yml` at commit `7af43311163a85115014ed2cefa152470f5b1cce` (`v0.4.0`) and passes the input `scopes`, one scope on each line: `ansible`, `argocd`, `ci`, `deps`, `docs`, `helm`, `infra`, `k8s`, `main`, `security`, `spec`, `templates`, `terraform`, `tf` and `tools`.
- The job grants `pull-requests: read` only. The permission `contents: read` leaves, because the called job checks out no file.
- The title check accepts the same scopes as with `v0.3.2`. With `v0.4.0` it no longer checks the commit subject of a pull request with one commit. The squash commit of infra gets the pull request title.
- The comment of the caller and README.md, "Releases", describe the list of the caller. The head comment of `.github/labels.yml`, where a person adds a scope label, says to add the scope to the caller too.
- The pins in `ci.yml` and `release-caller.yml` do not change. Renovate moves them.
- No test reads the workflow. `actionlint`, `zizmor` and a live run are the proof.
- The change fits one pull request.

## Capabilities
- `pr-title-scopes` (modified): the caller passes the scopes. The title check reads no labels file.

## Impact
- Each pull request into `main` runs the new caller. The check name does not change, so the ruleset `main` needs no change.
- A change that adds a `scope/*` label adds the scope to the caller too. No job compares the two lists. The scenario "The scopes of the issue titles" of the spec gives the command that does.

## Feasibility
Confirmed on 2026-11-30:
- `gh api repos/dan-petty/github-workflows/releases` gives `v0.4.0` as the newest release. The ref of the tag `v0.4.0` names commit `7af43311163a85115014ed2cefa152470f5b1cce`.
- At that commit, `pr-title.yml` declares the input `scopes` (`string`, `required: true`), asks for `pull-requests: read` only, checks out no file, passes the input to the input `scopes` of action-semantic-pull-request v6.1.4, and sets no `validateSingleCommit`. `src/validatePrTitle.js` of that action at commit `66e72920af32222769c386d81f89656ebcb6d6d5` matches each line against the whole scope.
- `actionlint` does not read a remote reusable workflow. So a scratch folder held `pr-title.yml` of `v0.4.0` and a caller that names it as a local file. `mise exec -- actionlint` (1.7.12) refused the caller of `main` with `input "scopes" is required` and accepted the caller of this change.
- `scripts/pr-title-scopes.sh` of the tag `v0.3.2`, run with `.github/labels.yml`, prints 15 scopes: the same set as the new input.
- `gh api repos/dan-petty/infra` gives `squash_merge_commit_title` `PR_TITLE`, with squash as the only merge method, as `github/repository.yaml` declares.
- `git diff v0.3.2 v0.4.0` of dan-petty/github-workflows changes neither `k8s-validate.yml`, `scripts/k8s-validate.sh` nor `release.yml`, so the other two pins can move later.

## Existing Tool Considered
The input `scopes` of amannn/action-semantic-pull-request (https://github.com/amannn/action-semantic-pull-request, MIT), which the reusable workflow passes on, covers the need. Renovate moves a pin, but it cannot add an input. This change builds nothing and deletes no internal code.
