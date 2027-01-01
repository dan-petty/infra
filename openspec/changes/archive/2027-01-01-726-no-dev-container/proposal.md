# Proposal: #726

## Why
The section "Tools" of `README.md` names "the devcontainer of the repository" as a place to run the checks. The repository has none (#726)

## What Changes
- The section "Tools" of `README.md` says that the repository has no dev container.
- It gives the `podman run` command of the devtools image as the way to run a check locally.

The change is documentation and alters no behavior that a consumer observes, so it has no spec delta. It fits one pull request.

## Capabilities
None: no spec changes.

## Impact
The section "Tools" of `README.md`.

## Feasibility
- `git ls-files` shows no `devcontainer.json`.
- `bash tests/test-k8s-bases.sh` passes through the `podman run` command of the section.

## Existing Tool Considered
The devtools image already holds each tool of the checks. The change adds no tool and deletes no code.
