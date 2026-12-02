# Design

## Decisions
- **Delete a case that compares a setting to its literal.** The comparison fails only when a person changes the value on purpose, and it finds no defect.
- **Keep a case that runs behavior.** A play that makes a role fail, a template that renders under changed input, a script exit code, and a comparison of two sources (the chart pin and `version.txt`, the reserved projects of the chart and of the selector) stay.
- **Keep a case that guards a safety or security rule that a gate relies on.** The owner list of the pull request names each of them.
- **Change a scenario to state the behavior.** A requirement stays true when its test goes away, so the scenario names the effect on Renovate and not the removed case.

## Rejected alternatives
- **Delete `tests/test-renovate-presets.sh` with all its cases.** `ci.yml` runs the script, and another change owns that file.
- **Replace each deleted case with `renovate-config-validator`.** The validator checks the shape and not the value, so it does not replace a value check, and the check "Workflows / Lint" already validates the repository file.
