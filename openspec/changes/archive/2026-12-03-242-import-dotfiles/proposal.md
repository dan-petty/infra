# Proposal: import dan-petty/dotfiles into tf/github/dan-petty

## Why
ADR 0041 of dan-petty/devops-cli asks that the first apply of a root changes no setting on GitHub. The root `tf/github/dan-petty` exists (#241) and holds no entry. The repository `dan-petty/dotfiles` is the probe: its import proves the design before the other repositories (#243).

## What Changes
- `tf/github/dan-petty/repositories.yaml`: the entry `dotfiles` with its live values that differ from the defaults of the module, and `ruleset_id`, the ID of its live ruleset `main`.
- `tf/github/dan-petty/main.tf`: four `import` blocks with `for_each` over the entries (repository, vulnerability alerts, workflow permissions, and the ruleset `main` for an entry with a `ruleset_id`). The field `ruleset_id` joins the allowed keys, and the module call drops it. The local `imports` holds the import IDs, and the output `imports` shows them.
- `tf/github/dan-petty/variables.tf`: the variable `import_existing`, true by default.
- The test `tests/repositories.tftest.hcl` reads the import IDs of a fixture, and plans the real file.
- The README of the root describes the import blocks and the order to add an entry.

## Capabilities
### Modified Capabilities
- `tf-github-root`: the file of the entries holds an entry, and the root imports each entry.

## Impact
- No setting changes on GitHub. The plan of a person prints `4 to import, 0 to add, 0 to change, 0 to destroy`.
- Pending a person: the owner moves the rule `code_quality` of the live ruleset `main` of `dan-petty/dotfiles` to a new ruleset `quality`, and runs the plan and the apply by hand (script in a comment of #242). The change does not do these steps.
- The module does not manage `quality`, so the entry holds no ID of it.
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-03 with OpenTofu 1.13.11. A scratch copy of the root with no backend and no token planned against the public repository and printed `Plan: 4 to import, 0 to add, 0 to change, 0 to destroy.` OpenTofu 1.13.11 crashes on an import block under `mock_provider` (`Importing is not supported in testing context`), so the offline test sets `import_existing` to false. The plan with the real state and a token of the owner was not run.

## Existing Tool Considered
OpenTofu `import` blocks with `for_each` and the provider `integrations/github` 6.13.0 (MIT). The change adds no script and no command. The only hand-written part is the entry with the live values, which the owner reviews in the plan.
