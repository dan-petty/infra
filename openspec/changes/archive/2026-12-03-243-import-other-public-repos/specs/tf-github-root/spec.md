## MODIFIED Requirements

### Requirement: Import blocks bring each entry into the state
The root SHALL hold `import` blocks with `for_each` over the entries. Each entry MUST import its repository, its vulnerability alerts setting and its workflow permissions with the ID `<repository>`, and an entry with a `ruleset_id` MUST also import its ruleset `main` with the ID `<repository>:<ruleset_id>`. The key `ruleset_id` MUST NOT reach the module.

#### Scenario: The test reads the import IDs of a fixture
- **WHEN** `tests/test-tf-github-root.sh` plans a fixture with the entry `example-one` that holds `ruleset_id: 123456` and the entry `example-two` that holds none
- **THEN** the output `imports` holds the repository ID of each entry, and the ruleset ID `example-one:123456` for the first entry only

#### Scenario: The plan of a person imports the entry dotfiles
- **WHEN** a person runs `devops tf plan tf/github/dan-petty` after the owner moves `code_quality` of the live ruleset `main` of `dan-petty/dotfiles` to a ruleset `quality`
- **THEN** the plan counts 4 imports for the entry `dotfiles`: its repository, its vulnerability alerts setting, its workflow permissions and its ruleset `main`

## ADDED Requirements

### Requirement: Release imports follow an entry with a release
An entry with a `release` MUST also import its environment `release` with the ID `<repository>:release`, its branch policy with the ID `<repository>:release:<release_policy_id>` and its variable with the ID `<repository>:release:RELEASE_APP_CLIENT_ID`. The key `release_policy_id` MUST NOT reach the module, and the plan MUST fail when an entry holds a `release` and no `release_policy_id`.

#### Scenario: The test reads the release IDs of a fixture
- **WHEN** `tests/test-tf-github-root.sh` plans a fixture with the entry `example-release` that holds a `release` and `release_policy_id: 654321`, and the entry `example-plain` that holds none
- **THEN** the output `imports` holds the environment, the branch policy and the variable IDs for the first entry only

#### Scenario: A release with no policy ID fails the plan
- **WHEN** `tests/test-tf-github-root.sh` plans a fixture with an entry that holds a `release` and no `release_policy_id`
- **THEN** the plan fails on the output `imports`

### Requirement: The file of the entries holds each public repository
The file `repositories.yaml` SHALL hold an entry for each public repository of the owner account that is not archived, with `devops-cli` last. Each entry MUST hold the live values that differ from the defaults of the module. The README of the root MUST give the numbered steps of the owner and the counts of the first plan.

#### Scenario: The plan of a person imports the entries
- **WHEN** a person runs `devops tf plan tf/github/dan-petty` with an empty state, after the owner moves `code_quality` and `code_coverage` of each live ruleset `main` to a ruleset `quality`
- **THEN** the plan prints `44 to import, 0 to add, 1 to change, 0 to destroy`, and the one change is the empty required status checks rule of `danielpetty.com` (dan-petty/infra#382)

#### Scenario: The README holds the steps of the owner
- **WHEN** the check runs `git grep -n 'Steps of the owner' tf/github/dan-petty/README.md`
- **THEN** the command prints the heading of the numbered steps
