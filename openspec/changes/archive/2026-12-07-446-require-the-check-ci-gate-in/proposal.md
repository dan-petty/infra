# Proposal

## Why

The live ruleset `main` of dan-petty/dreamscaper (ID 28085013) requires only the check `PR title / Semantic PR title`, so a pull request with a failed build or a test can merge (#446). The issue reports that the repository runs one gate job, `CI gate`, on each pull request into `main` with no path filter and with `if: always()`, and that its Copier answer `required_checks` names it. The entry `dreamscaper` of `tf/github/dan-petty/repositories.yaml` sets `required_checks` to the title check alone (`tf/github/dan-petty/repositories.yaml:40-41`), and that field replaces the module default `["CI gate", "PR title / Semantic PR title"]` of `tf/modules/github-repository/variables.tf:63`, which the module writes with the integration 15368 of GitHub Actions (`tf/modules/github-repository/variables.tf:64`).

## What Changes

- Delete the field `required_checks` and its one item, lines 40 and 41, from the entry `dreamscaper` of `tf/github/dan-petty/repositories.yaml`, so the module default `["CI gate", "PR title / Semantic PR title"]` applies. The entry keeps `description`, `visibility`, `has_projects`, `has_wiki`, `ruleset_allowed_merge_methods` and `ruleset_id`, and no other line of the file changes.
- Change the requirement `The file of the entries holds each public repository` of the capability `tf-github-root`, so that it states the rule of `tf/github/dan-petty/repositories.yaml:3`: an entry holds only the fields of the module whose live value differs from the module default, so a field that an entry omits takes the default. This change applies that rule to one entry, and the delta keeps the two scenarios that the requirement holds.
- Correct step 4 of the sequence of `devops tf converge` in `tf/github/dan-petty/README.md`. It says that the command stops on a change that is not the removal of an empty rule of required status checks, so it says that the converge refuses the update of the ruleset `main` that this change makes. The command allows `create` and `update` of the resource types in `CONST_TF_CONVERGE_ALLOWED_RESOURCE_TYPES` (`devops_cli/config/constants.py`, `devops_cli/tf/converge.py` step 3), and the step now says so.
- Change no other entry and no module file: the README names `dreamscaper` in the list of the entries and in the paragraph on `require_extra_approval_for_unattributed_changes` only, and names no required check of it.
- The change has a spec delta and does not set `skip_specs`: it changes the checks that GitHub enforces on a pull request of dan-petty/dreamscaper, which a person observes at the merge, and it changes the rule that the file of the entries follows.
- Rejected: list both checks in the entry. It repeats the module default, and the entry would carry a value that a later change of the default silently makes stale.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `tf-github-root`: The file of the entries holds each public repository

## Impact

- Data: `tf/github/dan-petty/repositories.yaml`, the entry `dreamscaper` only.
- Docs: `tf/github/dan-petty/README.md`, step 4 of "Converge".
- Specs: the delta `specs/tf-github-root/spec.md` of this change, archived into `openspec/specs/tf-github-root/spec.md`.
- Live GitHub: the plan of `devops tf converge tf/github/dan-petty` changes one resource, the ruleset `main` of dan-petty/dreamscaper, adds no resource and destroys none, and after the apply that ruleset requires `CI gate` and `PR title / Semantic PR title`, each with integration 15368.
- No template, no module input and no module default changes, so no consumer of infra changes. The commit type `fix` gives the next patch version (README.md, "Releases").
- Out of scope: the rule `code_quality` stays in the ruleset `quality` (ADR 0041 section 3 of dan-petty/devops-cli), and dan-petty/devops-cli#7497 deletes the onboard check that reports it as missing from `main`.

## Feasibility

- The premise in this repository: `read_file` of `tf/github/dan-petty/repositories.yaml` lines 35 to 46 shows the entry `dreamscaper` with `required_checks:` at line 40 and its one item `- PR title / Semantic PR title` at line 41, and `ruleset_id: 28085013` at line 46. Line 3 of the same file says "An entry holds the live values that differ from the defaults of the module, and the field ruleset_id, the ID of the live ruleset main, for the import blocks of main.tf."
- The module default: `tf/modules/github-repository/variables.tf:63` sets `required_checks = optional(list(string), ["CI gate", "PR title / Semantic PR title"])` and line 64 sets `required_check_integration_id = optional(number, 15368)`. `tf/modules/github-repository/main.tf:84-100` writes the rule `required_status_checks` from that list, with `integration_id = ... var.settings.required_check_integration_id` at line 96, and line 85 writes the rule only when the list holds a check.
- Probe with OpenTofu v1.13.11 on a scratch copy of `tf/` outside the repository: a test file with two runs of the module `tf/modules/github-repository` with the settings of the entry `dreamscaper`, one with the field deleted and one with the field as the file holds it. The first run asserted the rule holds `CI gate|15368` and `PR title / Semantic PR title|15368`; the second asserted it holds only `PR title / Semantic PR title|15368`. Both runs passed: `Success! 2 passed, 0 failed.` So deleting the field adds `CI gate` and keeps the title check, each from GitHub Actions.
- Probe with the same copy: with lines 40 and 41 deleted from `repositories.yaml`, `tofu test` in `tf/github/dan-petty` printed `Success! 7 passed, 0 failed.`, so the file still names only keys of the schema and the plan of the entries still holds.
- The other fields of the entry cannot change: the module call merges `{ name = each.key }` with the fields of the entry (`tf/github/dan-petty/main.tf:64`), so only the omitted key falls back to its default. `has_projects`, `has_wiki` and `ruleset_allowed_merge_methods` are explicit values, and `ruleset_id` never reaches the module.
- The apply path: `devops tf converge --help` of devops-cli 0.305.3 says "It stops before the apply on any plan count that is not allowed", and `devops_cli/tf/converge.py:17-18` gives the rule: "0 to destroy, 0 replaces, and `create`/`update` changes only for resource types in `CONST_TF_CONVERGE_ALLOWED_RESOURCE_TYPES`", which holds `github_repository` and `github_repository_ruleset` (`devops_cli/config/constants.py:2760-2762`). So the update of the ruleset `main` of `dreamscaper` passes the check and the command applies it. The dry run of the command prints the requests of a run and makes none, and the run prints the counts of its plan (`devops_cli/tf/converge.py:564-578`), which is where the counts of the post-merge step come from.
- The checks of this repository that read the file: the job OpenTofu of `.github/workflows/ci.yml` runs `tofu fmt`, tflint, `trivy config` and `tofu validate` of `tf/github/dan-petty`, the job Repository checks runs `tests/test-tf-github-root.sh`, which runs `tofu test` in the root (`tests/test-tf-github-root.sh:10-11`), and the job Workflows runs `yamllint --strict` on each tracked YAML file (README.md, "Checks"). The run of `tests/test-tf-github-root.sh` on the tree of `origin/main` printed `Success! 7 passed, 0 failed.` and `yamllint --strict tf/github/dan-petty/repositories.yaml` exited 0.
- Confirmed live on 2026-12-08: `devops gh api repos/dan-petty/dreamscaper/rulesets/28085013` returns a rule `required_status_checks` with the one context `PR title / Semantic PR title` and integration 15368, and `.github/workflows/ci.yml` exists in dan-petty/dreamscaper. Not confirmed: the answer `required_checks: CI gate` of dan-petty/dreamscaper and the lines of `ci.yml`, which come from the issue (the triage of dan-petty/dreamscaper#40). The plan counts and the two contexts are the acceptance criteria of the post-merge step, which an agent reads with `devops gh api repos/dan-petty/dreamscaper/rulesets/28085013`.
- The change deletes no internal code: it deletes two lines of data.

## Existing Tool Considered

The provider `integrations/github` 6.13.0 (MIT, maintained, last activity 2026-12-03 in the alternatives check of #446; pinned by `tf/github/dan-petty/versions.tf`) supplies the resource `github_repository_ruleset`, which the module `tf/modules/github-repository` already wraps, and the module default supplies the two checks with the integration 15368. The change adds no code and has no build cost; the only hand-written part is the deletion of two lines, which the plan of the converge shows before it applies.

## Dependencies

None.
