# Proposal: let the github-repository module write the live rulesets

## Why
ADR 0041 of dan-petty/devops-cli asks that the first apply of a root changes no setting on GitHub. A scratch plan of the root with the live values of the seven public repositories showed `will be updated` for the ruleset `main` of six repositories, because the module could not write their live values (#381). So #243 could not reach `0 to change`.

## What Changes
- `tf/modules/github-repository`: nine new optional fields of `settings`: `required_checks_any_source`, `ruleset_ref_include`, `ruleset_allowed_merge_methods`, `ruleset_review_thread_resolution`, `ruleset_do_not_enforce_on_create`, `code_scanning`, `code_scanning_alerts_threshold`, `code_scanning_security_alerts_threshold` and `homepage_url`. Each default writes the baseline, so a current consumer sees no change. Three validations check the lists and the thresholds.
- `tf/github/dan-petty/main.tf`: the new keys join `allowed_keys`.
- The tests of the module and of the root cover the new fields. The README of the module lists them with an example.

## Capabilities
### Modified Capabilities
- `github-repository-module`: the ruleset can hold the live values.

## Impact
- No repository joins the root: that is #243.
- The empty required status checks rule of danielpetty.com stays out. The provider needs one `required_check` per rule, so the module cannot write it (#382). The scratch plan after this change shows that one update, and the vulnerability alerts setting of github-workflows, which an anonymous read cannot see.
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-03 with OpenTofu 1.13.11. A scratch copy of the root with no backend and anonymous read, with one entry for each of the seven repositories with its live values, printed `Plan: 28 to import, 0 to add, 2 to change, 0 to destroy.` The two changes are the empty rule of danielpetty.com and the vulnerability alerts of github-workflows. Before the change, the plan showed an update of the ruleset of six repositories.

## Existing Tool Considered
The provider integrations/github 6.13.0 (MIT) already has an argument for each value. The module only exposes them. No new tool is needed.
