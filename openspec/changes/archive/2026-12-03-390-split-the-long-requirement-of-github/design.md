# Design

## Decisions

- **Split by the thing that the field changes.**: The ruleset fields, the CodeQL rule, the checks and the homepage each become one requirement, so each requirement states one behavior.
- **Repeat the baseline rule in each new requirement.**: The text "Each default MUST write the baseline" applies to each field, so each requirement that holds fields states it.
- **Keep the empty list prohibition with the checks.**: The rule of the empty list is about the required status checks rule, so it goes with `required_checks_any_source`.
- **A scenario for the homepage.**: The test `homepage_url_reaches_the_repository` already proves this field, so the new requirement has a scenario that states it.
- **A REMOVED and ADDED delta, not a MODIFIED one.**: The check refuses a MODIFIED requirement that drops a scenario of the current requirement, and all four scenarios cannot stay in a short requirement of one behavior. The first new requirement gets a new name, because OpenSpec refuses one name in both deltas.

## Rejected alternatives

- **Cut the text and drop the list of fields.**: The list is the contract of the module, and the spec would lose requirements.
- **Ignore the warning.**: `devops openspec check` would stay red on main for each change.
