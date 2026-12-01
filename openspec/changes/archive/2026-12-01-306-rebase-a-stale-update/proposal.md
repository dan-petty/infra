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
- An open pull request merges itself on any day, also a major update and also one that needed no
  rebase. Before, outside the schedule of an update, Renovate did not merge its pull request unless a
  person ticked the rebase box. A merge that acts on a system, such as a k3s update of
  dan-petty/homelab that upgrades its nodes, can thus occur on any day.
- Renovate rebases a branch that is behind `main` and does not merge it in the same run. So a green
  pull request merges only when `main` did not move since its last rebase. A repository whose `main`
  moves often merges its updates later, security fixes included. One merge moves `main`, so the other
  open pull requests of the repository are rebased again. dan-petty/devops-cli merges its security
  fixes with GitHub auto-merge, which this rule does not hold back.
- A new version of an open update can change its branch on any day.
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
- The source of Renovate 45.6.4 agrees. `lib/workers/repository/update/branch/index.ts` leaves a
  branch before the merge check when `updateNotScheduled` is `false` and the time is outside the
  schedule. `reuse.ts` of the same folder rebuilds a branch that is behind the base branch, whatever
  its checks show, and a run that commits to a branch does not merge it.
- Cost, from the commits on `main` and one sampled check run of each repository, 2026-11-24 to
  2026-12-01, with one Renovate run each 2 hours: `main` had a new commit before 74% of the runs in
  dan-petty/homelab, 87% in dan-petty/devops-cli and 31% in dan-petty/danielpetty.com. One open pull
  request thus costs about 50 billed runner minutes each day in homelab (6 minutes for each check
  run) and 30 in danielpetty.com (8 minutes).

## Existing Tool Considered
Renovate: its default values do the work. The change removes two lines, builds nothing and deletes no internal code.
