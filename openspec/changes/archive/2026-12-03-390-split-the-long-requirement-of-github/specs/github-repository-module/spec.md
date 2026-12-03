## REMOVED Requirements

### Requirement: The ruleset can hold the live values
**Reason**: The text has more than 500 characters. Four requirements of one behavior each replace it, and keep each SHALL, each MUST and each scenario.
**Migration**: Read "The ruleset fields can hold the live values", "The code scanning rule can be tuned", "The checks can have no integration" and "The repository can hold a homepage".

## ADDED Requirements

### Requirement: The ruleset fields can hold the live values
The module SHALL let `settings` name the ref conditions of the ruleset `main` (`ruleset_ref_include`), its merge methods (`ruleset_allowed_merge_methods`, which default to the methods of the repository), `required_review_thread_resolution` (`ruleset_review_thread_resolution`) and `do_not_enforce_on_create` (`ruleset_do_not_enforce_on_create`). Each default MUST write the baseline.

#### Scenario: The live pull request rule
- **WHEN** `tofu test` plans the module with `ruleset_allowed_merge_methods = ["merge", "squash", "rebase"]` and `ruleset_review_thread_resolution = true`.
- **THEN** The pull request rule allows the three methods and requires thread resolution, and the repository keeps its own merge methods.

### Requirement: The code scanning rule can be tuned
The module SHALL let `settings` set the two thresholds of the CodeQL rule and a switch that removes the CodeQL rule (`code_scanning`). Each default MUST write the baseline.

#### Scenario: No code scanning rule
- **WHEN** `tofu test` plans the module with `code_scanning = false`.
- **THEN** The ruleset `main` holds no code scanning rule.

#### Scenario: A threshold that the provider does not accept
- **WHEN** `tofu test` plans the module with `code_scanning_alerts_threshold = "critical"`.
- **THEN** The run fails on the validation of `settings`.

### Requirement: The checks can have no integration
The module SHALL let `settings` name the checks that have no `integration_id` (`required_checks_any_source`). The default MUST write the baseline. The module SHALL NOT write a required status checks rule with an empty list, because the provider needs one check.

#### Scenario: A check that any source can report
- **WHEN** `tofu test` plans the module with `required_checks = ["CI gate", "CodeQL"]` and `required_checks_any_source = ["CodeQL"]`.
- **THEN** The check `CodeQL` has no `integration_id`, and the check `CI gate` keeps `required_check_integration_id`.

### Requirement: The repository can hold a homepage
The module SHALL let `settings` set `homepage_url` of the repository. The default MUST write the baseline.

#### Scenario: The homepage reaches the repository
- **WHEN** `tofu test` plans the module with `homepage_url = "https://example.com/"`.
- **THEN** The repository holds the homepage `https://example.com/`.
