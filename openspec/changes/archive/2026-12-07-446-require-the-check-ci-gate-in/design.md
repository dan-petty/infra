# Design

## Context

The root `tf/github/dan-petty` calls the module `tf/modules/github-repository` for each entry of `repositories.yaml`, and the module writes the ruleset `main` of the repository from the input `settings` (`tf/github/dan-petty/main.tf:60-65`). The input has `optional()` defaults, so an entry that names a field replaces the default and an entry that omits it takes the default. The file of the entries follows one rule (`tf/github/dan-petty/repositories.yaml:3`): an entry holds the values that differ from the defaults of the module. See proposal.md for why the entry `dreamscaper` takes the default for the required status checks instead of naming the check.

## Goals / Non-Goals

**Goals:**

- The entry `dreamscaper` holds no `required_checks`, so the module default `["CI gate", "PR title / Semantic PR title"]` with integration 15368 reaches the ruleset `main` of dan-petty/dreamscaper.
- The pull request changes one file and two lines, and the plan of `devops tf converge tf/github/dan-petty` changes one resource, adds none and destroys none.

**Non-Goals:**

- No change of the module `tf/modules/github-repository`, of its default, or of the other seven entries.
- No change of the rule `code_quality` of the live ruleset `main`: the converge moves it to the ruleset `quality` (ADR 0041 section 3), and dan-petty/devops-cli#7497 deletes the onboard check that reports it as missing.
- No correction of `tf/github/dan-petty/README.md:103-105`, which states the older rule of the counts check (see Risks).

## Decisions

- **Delete the field and take the module default.** `tf/modules/github-repository/variables.tf:63-64` gives the two checks with integration 15368, and the entry keeps only the fields of the module whose live value differs from the module default. A probe with OpenTofu v1.13.11 on a scratch copy of `tf/` planned the module twice with the settings of the entry, once with the field deleted and once with the field as the file holds it: the first plan held `CI gate|15368` and `PR title / Semantic PR title|15368`, the second held `PR title / Semantic PR title|15368` only, and both runs passed. So the deletion adds `CI gate` and keeps the title check.
- **Two lines, one file.** The module call merges `{ name = each.key }` with the fields of the entry (`tf/github/dan-petty/main.tf:64`), so only the omitted key falls back to its default: `has_projects`, `has_wiki` and `ruleset_allowed_merge_methods` are explicit values, and `ruleset_id` never reaches the module. The plan therefore changes the ruleset `main` of `dreamscaper` and no other repository.
- **The spec delta changes the requirement text and keeps its two scenarios.** The requirement `The file of the entries holds each public repository` becomes the rule of `repositories.yaml:3` that this change applies: an entry holds only the fields of the module whose live value differs from the module default, so an omitted field takes the default. A new scenario would need a `behavior` group whose test names it, and this change adds no code (the plan of #239 records the same limit), so the delta keeps the scenarios that the base spec holds.
- **The live converge is the proof, not a test.** The checks of CI run with no cluster and no token, so they can show that the file is valid, not that GitHub holds the two checks. The converge prints the counts of its plan and refuses a destroy or a change of another resource type (`devops_cli/tf/converge.py:17-18` of devops-cli 0.305.3), and `devops gh api repos/dan-petty/dreamscaper/rulesets/28085013` gives the live rule. The dry run of the command prints the requests of a run and makes none, so the counts of the post-merge comment come from the run, not from the dry run.
- **The plan of the branch stays the review step, not a task.** It needs the kubeconfig of the cluster and a token of the owner, and no workflow plans the root (`tf/github/dan-petty/README.md:164-165`), so the closing pull request cannot run it. It stays a bullet before the merge in the tasks, and the converge after the merge is the acceptance criterion.

## Rejected alternatives

- **List both checks in the entry.** It repeats the module default (`tf/modules/github-repository/variables.tf:63`) and breaks the rule of `repositories.yaml:3`, and the entry would carry a value that a later change of the default silently makes stale.
- **Set `required_checks: []`.** The module writes the rule only when the list holds a check (`tf/modules/github-repository/main.tf:85`), so an empty list removes the rule and with it the title check.
- **Change the module default or another line of the module.** The module serves the root of this repository, the private root of dan-petty/homelab and each other root (`tf/modules/github-repository/README.md:23-27`), and a consumer takes a module change only at a new release tag (README.md, "Pin a release"). #446 also leaves module files out of scope.
- **Add a Terraform case that reads the entries file.** `openspec/config.yaml` refuses a test that reads a value of the file as the proof of a scenario, the case would change a second file, and the root test `tf/github/dan-petty/tests/repositories.tftest.hcl` already plans the real file in its first run without asserting its values.
- **Change `github/repository.yaml`, the baseline of infra itself.** It holds the required checks of infra (`github/repository.yaml:82`), not of `dreamscaper`, and `devops repos onboard` applies it to a new repository only.

## Risks / Trade-offs

- A pull request of dan-petty/dreamscaper that is open at the converge reports no `CI gate`, so GitHub holds it until a new head arrives. → The post-merge step checks each open pull request first, and stops and comments the evidence when one reports no `CI gate`; giving it a new head is not part of this change.
- The live ruleset of dan-petty/dreamscaper is unconfirmed (proposal, Feasibility): this run holds no credential for that repository. → The post-merge `devops gh api` read answers it, and a value that differs from the acceptance criteria stops the review instead of hiding in a plan count.
- `tf/github/dan-petty/README.md:103-105` states the older rule of the counts check ("changes anything but the removal of an empty rule of required status checks"). devops-cli 0.305.3 allows an `update` of a `github_repository_ruleset` (`devops_cli/tf/converge.py:17-18`, `devops_cli/config/constants.py:2760-2762`), so the converge applies this change. The README stays as it is, because the acceptance criterion keeps the pull request to one file.
