# Design

## Decisions

- **One list for the checks with no source.**: `required_checks` stays a list of strings, so each current entry stays valid. `required_checks_any_source` names the checks that have no `integration_id`. A list of objects would break each current entry.
- **Prefix the ruleset fields.**: `ruleset_` marks a field of the ruleset `main`. `code_scanning` and its thresholds name the CodeQL rule, as the provider does.
- **No value for the merge methods means the methods of the repository.**: The current rule stays the default. A repository that allows squash only but whose ruleset allows three methods (dreamscaper, danielpetty.com) names the live list.
- **No field for the empty status checks rule.**: The provider needs one `required_check`. The module would need a workaround to write the rule, so the value moved to #382.
- **No test of a default value.**: The tests check the effect of each field, as #350 asks.

## Rejected alternatives

- **Move each live ruleset to the baseline.**: This changes settings that the owner set on purpose, and ADR 0041 wants no change in the first apply.
- **One map of overrides for the whole ruleset.**: It hides the schema that `allowed_keys` and the validations check.
