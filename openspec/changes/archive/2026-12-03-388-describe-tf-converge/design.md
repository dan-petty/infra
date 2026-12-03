# Design

## Decisions

- **Name the section "Converge".**: The command does the steps that the section "Steps of the owner" listed, so the section describes the command and its order.
- **Keep `devops tf plan` for the review of a branch.**: A reviewer reads the plan before the merge. The README says that the apply stays inside converge and that `devops tf apply` is not run on this root.
- **Keep `devops tf drift`.**: Converge ends with the drift check, and a person or an agent can run the check alone.
- **Say that the module does not manage `quality`.**: This is still true. Converge creates the ruleset, and the root imports no ID of it.
- **Describe #382 as done.**: The empty rule of `danielpetty.com` was deleted, and the first apply changed 0 resources.

## Rejected alternatives

- **Keep the owner steps as a fallback.**: Converge is idempotent and safe to run twice, and a second path would go out of date.
- **Copy the checks of converge into the README.**: The command and ADR 0046 are the source. The README gives the order and points to them.
