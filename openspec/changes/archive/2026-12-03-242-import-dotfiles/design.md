# Design

## Decisions

- **Import with `import` blocks and `for_each` in `main.tf`.**: OpenTofu 1.7 and later allow `for_each` in an import block. The blocks stay in the code, because a block for a resource that the state holds does nothing, and a plan after a loss of the state imports again.
- **Import four resources for each entry.**: The module declares `github_repository`, `github_repository_vulnerability_alerts`, `github_workflow_repository_permissions` and `github_repository_ruleset.main`. Each entry has the first three. The ruleset is imported when the entry has a `ruleset_id`, with the ID `<repository>:<ruleset_id>`.
- **Put `ruleset_id` in the entry and drop it before the module call.**: The module has no such setting. The entry stays the one source of the values and the import ID.
- **Hold only the `main` ruleset.**: The module does not manage a ruleset `quality`, so an import of it has no resource to target. The owner moves `code_quality` in GitHub, and the ruleset stays outside the state.
- **Add the variable `import_existing`.**: OpenTofu 1.13.11 crashes on an import block under `mock_provider`. The test sets the variable to false. The default is true, so the owner always imports.
- **Show the IDs in the output `imports`.**: The test reads the IDs of a fixture, because the blocks get no offline run.

## Rejected alternatives

- **`tofu import` for each resource.**: The command runs once for each resource and records nothing in the code.
- **A script that reads the live values and writes the entry.**: The script is code to keep. The plan already compares each recorded value with the live repository.
- **No offline test of the IDs.**: The ID format `<repository>:<ruleset_id>` is easy to get wrong, and a wrong ID fails only at the plan of the owner.
