## MODIFIED Requirements

### Requirement: The file of the entries holds each public repository
The file `repositories.yaml` SHALL hold an entry for each public repository of the owner account that is not archived, with `devops-cli` last. Each entry MUST hold only the fields of the module whose live value differs from the module default, so a field that an entry omits takes the default. The README of the root MUST describe `devops tf converge` with its steps in order, and the counts of the first plan.

#### Scenario: The plan of a person imports the entries
- **WHEN** `devops tf converge tf/github/dan-petty` plans with an empty state, after it moves `code_quality` and `code_coverage` of each live ruleset `main` to a ruleset `quality`
- **THEN** the plan prints `44 to import, 0 to add, 0 to change, 0 to destroy` once the empty rule of `danielpetty.com` is deleted (dan-petty/infra#382)

#### Scenario: The README holds the steps of the owner
- **WHEN** the check runs `git grep -n 'devops tf converge' tf/github/dan-petty/README.md`
- **THEN** the command prints the section "Converge" that gives the steps in order
