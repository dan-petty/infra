# Proposal: a red update gets new checks after main moves

## Why
`renovate/base.json` set `rebaseWhen: "conflicted"` and `updateNotScheduled: false` (#306). Renovate
merges a pull request only when each check passed, and it runs no failed job again. So an update that
failed for a cause outside it, such as a bad download or a fault of `main` that is fixed since,
stayed red until a newer version or a conflict appeared.

The Renovate documentation says that `rebaseWhen=conflicted` is not recommended with Renovate
automerge: <https://docs.renovatebot.com/configuration-options/#rebasewhen>.

## What Changes
- `renovate/base.json` sets neither `rebaseWhen` nor `updateNotScheduled`.
- `renovate/README.md` states the behavior.

## Capabilities
- `renovate-rebase` (new).

## Impact
- Renovate rebases each open automerge pull request that is behind `main`, also outside the
  schedule. Each rebase runs the checks of the repository again, so the private repositories use more
  runner time.
- A pull request that turns green after a rebase merges itself, also a major update.
- Renovate still leaves a branch with a commit of another author until the rebase box is ticked.
- The schedule still decides when Renovate opens a new pull request.
- The preset applies to each consumer from the merge, because a consumer reads it from `main`.
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-01 with the documentation of Renovate 45.6.4:
- `rebaseWhen` defaults to `auto`, which uses `behind-base-branch` for a repository that is
  configured to automerge. The same section says that `rebaseWhen=conflicted` is not recommended
  with Renovate automerge.
- `updateNotScheduled` defaults to `true`: Renovate then updates an existing pull request outside
  the schedule. `false` disables each update outside the scheduled hours.
- #306 records the case: the checks of dan-petty/devtools#159 ran against a `main` that was four
  commits older, and nothing ran them again.

## Existing Tool Considered
Renovate: its default values do the work. The change removes two lines, builds nothing and deletes no internal code.
