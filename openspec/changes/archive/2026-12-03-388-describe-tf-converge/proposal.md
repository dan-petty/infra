# Proposal: describe devops tf converge in the owner steps

## Why
`devops tf converge tf/github/dan-petty` (dan-petty/devops-cli#8164, ADR 0046) does the whole sequence of the first apply in one idempotent command: the move of `code_quality` and `code_coverage` to the ruleset `quality`, init, plan, the check of the counts, the apply and the drift check. It ran on 2026-12-03: 44 imported, 0 changed, no drift. The README of the root still tells the owner to move the rules by hand, to run plan and apply by hand, and says that only a person applies. It also says that #382 is open, but the empty rule of `danielpetty.com` was deleted.

## What Changes
- `tf/github/dan-petty/README.md`: the section "Steps of the owner" becomes "Converge" and describes the command and its order. The section "Plan and apply by the owner" becomes "Plan and apply": `devops tf plan` stays for the review of a branch, and the apply stays inside converge. The text on #382 and on the first plan says that the empty rule was deleted and that the first apply is done.
- `tf/modules/github-repository/README.md`: the move of `code_quality` and `code_coverage` is a step of converge, and the plan removes no rule of `danielpetty.com`.
- `README.md`: the row of `tf/github/` names converge and not the apply by hand.
- `openspec/specs/tf-github-root/spec.md`: the purpose, three requirements and their scenarios name converge.

## Capabilities
### Modified Capabilities
- `tf-github-root`: the README of the root names `devops tf converge` as the path of the apply, and the plan after the first apply shows no change.

## Impact
- Text only. No setting changes on GitHub, and no command runs.

## Feasibility
Confirmed on 2026-12-03 against `devops tf converge --help`, ADR 0046 and `src/devops_cli/tf/converge.py` of dan-petty/devops-cli. The command accepts only `tf/github/dan-petty`, from a clean `main` at `origin/main`. It stops before the apply on an add, a destroy, or a change other than the removal of an empty required status checks rule. The first run is in the comments of dan-petty/devops-cli#8164.

## Existing Tool Considered
`devops tf converge` is the tool. The change adds no script and no command.
