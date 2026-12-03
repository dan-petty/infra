# Proposal: split the long requirement of github-repository-module

## Why
`devops openspec check` and the strict validation of `devops openspec archive` print one warning on main (#390): the requirement "The ruleset can hold the live values" of the spec `github-repository-module` has more than 500 characters. It states nine fields and one prohibition in one text, and OpenSpec asks for requirements that each state one behavior.

## What Changes
- The requirement "The ruleset can hold the live values" leaves the spec. A requirement of the same name cannot be in both the REMOVED and the ADDED delta, so "The ruleset fields can hold the live values" takes the four fields of the ruleset `main` and its scenario.
- Three new requirements take the rest: "The code scanning rule can be tuned" (two thresholds and the switch `code_scanning`), "The checks can have no integration" (`required_checks_any_source` and the empty list prohibition) and "The repository can hold a homepage" (`homepage_url`).
- Each SHALL, each MUST, each default rule and each scenario stays. The module, its tests and its README do not change.

## Capabilities
### Modified Capabilities
- `github-repository-module`: the ruleset can hold the live values. The text of this requirement is replaced by four requirements.

## Impact
- No code changes. The tests of the module already cover each scenario.
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-03. `devops openspec check` on main prints `Totals: 24 passed, 1 failed (25 items)` with `requirements[5]: Requirement text is very long (>500 characters)` for `spec/github-repository-module`. No other spec has a warning.

## Existing Tool Considered
The OpenSpec CLI (`openspec validate --all --strict`) already finds the long requirement and states the fix. No new tool is needed. The change deletes no internal code.
