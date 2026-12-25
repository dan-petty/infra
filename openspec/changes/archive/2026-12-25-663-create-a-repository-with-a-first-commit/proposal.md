# Proposal: A new repository starts with a first commit

## Why

The module `github-repository` creates an empty repository. An empty repository has no branch `main`, so `devops repos onboard` cannot open the template pull request, and a person or an agent must push a first commit by hand (#663). Before dan-petty/devops-cli#7497, `devops repos onboard` created the repository with a first commit and the MIT license. The module creates it now (ADR 0041 of dan-petty/devops-cli).

## What Changes

- The module sets `auto_init = true`, and `license_template = "mit"` for a public repository.
- The module ignores later changes of both arguments, because the provider never reads them back. Without this, each plan of an imported repository would show a change.

## Capabilities

### Modified Capabilities

- `github-repository-module`: a new repository starts with a first commit, and an existing one plans no change of it.

## Impact

`tf/modules/github-repository`. The input `settings` does not change. A consumer gets the change with its next release tag, and its plan shows no change for a repository that exists.

## Existing Tool Considered

`devops repos onboard` had this step, and dan-petty/devops-cli#7497 deletes it, because two owners of one setting made bugs. The resource `github_repository_file` of the provider can also make a first commit, but then the state owns a file that each repository changes.
