## MODIFIED Requirements

### Requirement: No workflow holds the cluster or the settings token
The repository MUST hold no workflow that plans or applies `tf/github/`, because a fork pull request of a public repository can start a workflow. The README of the root MUST name the `devops tf` commands that a person or an agent runs, and MUST say that the apply stays inside `devops tf converge`.

#### Scenario: The README names the commands and no workflow plans the root
- **WHEN** the check runs `git grep -nE 'devops tf (init|plan|converge|drift) tf/github/dan-petty' tf/github/dan-petty/README.md` and `git grep -nE '(tofu|devops tf) (plan|apply)' -- .github/workflows`
- **THEN** the first command prints the commands of the README, and the second prints no line

### Requirement: Import blocks bring each entry into the state
The root SHALL hold `import` blocks with `for_each` over the entries. Each entry MUST import its repository, its vulnerability alerts setting and its workflow permissions with the ID `<repository>`, and an entry with a `ruleset_id` MUST also import its ruleset `main` with the ID `<repository>:<ruleset_id>`. The key `ruleset_id` MUST NOT reach the module.

#### Scenario: The test reads the import IDs of a fixture
- **WHEN** `tests/test-tf-github-root.sh` plans a fixture with the entry `example-one` that holds `ruleset_id: 123456` and the entry `example-two` that holds none
- **THEN** the output `imports` holds the repository ID of each entry, and the ruleset ID `example-one:123456` for the first entry only

#### Scenario: The plan of a person imports the entry dotfiles
- **WHEN** `devops tf converge tf/github/dan-petty` plans with an empty state, after it moves `code_quality` of the live ruleset `main` of `dan-petty/dotfiles` to a ruleset `quality`
- **THEN** the plan counts 4 imports for the entry `dotfiles`: its repository, its vulnerability alerts setting, its workflow permissions and its ruleset `main`

### Requirement: The file of the entries holds each public repository
The file `repositories.yaml` SHALL hold an entry for each public repository of the owner account that is not archived, with `devops-cli` last. Each entry MUST hold the live values that differ from the defaults of the module. The README of the root MUST describe `devops tf converge` with its steps in order, and the counts of the first plan.

#### Scenario: The plan of a person imports the entries
- **WHEN** `devops tf converge tf/github/dan-petty` plans with an empty state, after it moves `code_quality` and `code_coverage` of each live ruleset `main` to a ruleset `quality`
- **THEN** the plan prints `44 to import, 0 to add, 0 to change, 0 to destroy` once the empty rule of `danielpetty.com` is deleted (dan-petty/infra#382)

#### Scenario: The README holds the steps of the owner
- **WHEN** the check runs `git grep -n 'devops tf converge' tf/github/dan-petty/README.md`
- **THEN** the command prints the section "Converge" that gives the steps in order
