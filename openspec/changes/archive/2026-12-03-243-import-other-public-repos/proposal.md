# Proposal: import the other public repositories into tf/github/dan-petty

## Why
ADR 0041 of dan-petty/devops-cli asks that one root hold the settings of each public repository of the owner account. The root holds the entry `dotfiles` (#242) and the module writes the live rulesets (#381). The other public repositories still get their settings from `devops repos onboard`.

## What Changes
- `tf/github/dan-petty/repositories.yaml`: the entries `devcontainer-features`, `dreamscaper`, `devtools`, `infra`, `github-workflows`, `danielpetty.com` and `devops-cli` (last), each with the live values that differ from the defaults of the module, and `ruleset_id`. The four entries that have an environment `release` also hold `release` and `release_policy_id`.
- `tf/github/dan-petty/main.tf`: the key `release_policy_id` joins the allowed keys, and the module call drops it. Three `import` blocks import the environment `release`, its branch policy and its variable of each entry that has a `release`.
- `tf/github/dan-petty/outputs.tf`: the output `imports` shows the release IDs, and its precondition fails the plan when an entry holds a `release` and no `release_policy_id`.
- Tests: the fixtures `release.yaml` and `release-without-policy.yaml` and two runs in `tests/repositories.tftest.hcl`.
- The README of the root lists the entries, the first plan, and the numbered steps of the owner.

## Capabilities
### Modified Capabilities
- `tf-github-root`: the file of the entries holds the eight public repositories, and the root imports the environment `release` of an entry that has one.

## Impact
- No setting changes on GitHub, except one: the plan removes the empty required status checks rule of the ruleset `main` of `danielpetty.com`, because the provider cannot write it (dan-petty/infra#382, owner decision pending).
- The first plan of the owner prints `44 to import, 0 to add, 1 to change, 0 to destroy`, or `40 to import` after the apply of #242.
- Pending a person: move `code_quality` and `code_coverage` of each live ruleset `main` to a ruleset `quality`, decide #382, plan, apply the saved plan, and run the drift check. The steps are in the README of the root and in a comment of #243. The change does not do them.
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-03 with OpenTofu 1.13.11. The live values come from read-only calls of `devops gh api`. A scratch copy of the root with no backend and no token planned against the public repositories and printed `Plan: 44 to import, 0 to add, 1 to change, 0 to destroy.` The one change is the ruleset of `danielpetty.com`. An anonymous plan cannot read the vulnerability alerts setting, so a read with a token gave the value `false` for `github-workflows`. The plan with the real state and a token of the owner was not run.

## Existing Tool Considered
OpenTofu `import` blocks with `for_each` and the provider `integrations/github` 6.13.0 (MIT). The change adds no script and no command. The only hand-written part is the entries with the live values, which the owner reviews in the plan.
