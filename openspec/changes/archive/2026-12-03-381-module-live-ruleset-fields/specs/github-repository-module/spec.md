## ADDED Requirements

### Requirement: The ruleset can hold the live values
The module SHALL let `settings` name the ref conditions of the ruleset `main` (`ruleset_ref_include`), its merge methods (`ruleset_allowed_merge_methods`, which default to the methods of the repository), `required_review_thread_resolution` (`ruleset_review_thread_resolution`), `do_not_enforce_on_create` (`ruleset_do_not_enforce_on_create`), the two thresholds of the CodeQL rule, a switch that removes the CodeQL rule (`code_scanning`), the checks that have no `integration_id` (`required_checks_any_source`), and `homepage_url` of the repository. Each default MUST write the baseline. The module SHALL NOT write a required status checks rule with an empty list, because the provider needs one check.

#### Scenario: A check that any source can report
- **WHEN** `tofu test` plans the module with `required_checks = ["CI gate", "CodeQL"]` and `required_checks_any_source = ["CodeQL"]`.
- **THEN** The check `CodeQL` has no `integration_id`, and the check `CI gate` keeps `required_check_integration_id`.

#### Scenario: The live pull request rule
- **WHEN** `tofu test` plans the module with `ruleset_allowed_merge_methods = ["merge", "squash", "rebase"]` and `ruleset_review_thread_resolution = true`.
- **THEN** The pull request rule allows the three methods and requires thread resolution, and the repository keeps its own merge methods.

#### Scenario: No code scanning rule
- **WHEN** `tofu test` plans the module with `code_scanning = false`.
- **THEN** The ruleset `main` holds no code scanning rule.

#### Scenario: A threshold that the provider does not accept
- **WHEN** `tofu test` plans the module with `code_scanning_alerts_threshold = "critical"`.
- **THEN** The run fails on the validation of `settings`.
