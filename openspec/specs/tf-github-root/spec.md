## Purpose

The public repositories of the owner account are the entries of one OpenTofu root, which CI checks without a cluster and the owner plans and applies by hand, so a settings change is a reviewed change of a file.

## Requirements

### Requirement: The OpenTofu root of the owner account
The repository SHALL hold the root `tf/github/dan-petty` with OpenTofu and `integrations/github` 6.13.0 at exact versions, a `.terraform.lock.hcl`, the `kubernetes` backend with the namespace `tofu-state` and `secret_suffix = "github-dan-petty"`, a call of the module `github-repository` by a relative path, and `repositories.yaml` with the entries of the imported repositories.

#### Scenario: The checks of the new root pass
- **WHEN** the job `tofu` of `ci.yml` runs `tofu fmt -check -recursive tf/` and `tflint --recursive --config "$PWD/.tflint.hcl"`, and in `tf/github/dan-petty` runs `trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' tf/github/dan-petty`, then `tofu init -backend=false -lockfile=readonly` and `tofu validate`
- **THEN** each command exits 0, the format check lists no file, the trivy scan reports no finding, and the init reads the lock file with no change

### Requirement: The documentation names the new folder
README.md MUST name the folder `tf/github/` in its layout table and the new root in the OpenTofu row of its Checks table.

#### Scenario: The documentation names the folder and the check
- **WHEN** the check runs `git grep -n 'tf/github' README.md`
- **THEN** the command prints the layout row of `tf/github/` and the OpenTofu row that names `tf/github/dan-petty`

### Requirement: The guard against direct secret resources
CI MUST fail when a direct `github_*` secret or webhook resource appears under `tf/`.

#### Scenario: A secret resource under tf
- **WHEN** `tests/test-tf-github-resources.sh` runs on a tree that holds `resource "github_actions_secret"` in a file under `tf/`
- **THEN** the script prints the match and exits 1

#### Scenario: The guard runs over the tree
- **WHEN** the job `repository-checks` of `ci.yml` runs `tests/test-tf-github-resources.sh` on the tree of the change
- **THEN** the script prints no match and exits 0

### Requirement: An unknown key of an entry fails the plan
The root MUST take the path of the file of the entries from a variable and MUST fail the plan when an entry of that file holds a key that the schema does not name.

#### Scenario: The test plans a fixture with an unknown key
- **WHEN** `tests/test-tf-github-root.sh` runs `tofu test` in `tf/github/dan-petty` and the test plans the fixture that holds the key `vizibility`
- **THEN** the plan fails on the output `repositories`, and the output `unknown_keys` names the key `vizibility` of the entry

### Requirement: No workflow holds the cluster or the settings token
The repository MUST hold no workflow that plans or applies `tf/github/`, because a fork pull request of a public repository can start a workflow. The README of the root MUST name the `devops tf` commands that the owner runs.

#### Scenario: The README names the commands and no workflow plans the root
- **WHEN** the check runs `git grep -nE 'devops tf (init|plan|apply|drift) tf/github/dan-petty' tf/github/dan-petty/README.md` and `git grep -nE '(tofu|devops tf) (plan|apply)' -- .github/workflows`
- **THEN** the first command prints the commands of the owner, and the second prints no line

### Requirement: Import blocks bring each entry into the state
The root SHALL hold `import` blocks with `for_each` over the entries. Each entry MUST import its repository, its vulnerability alerts setting and its workflow permissions with the ID `<repository>`, and an entry with a `ruleset_id` MUST also import its ruleset `main` with the ID `<repository>:<ruleset_id>`. The key `ruleset_id` MUST NOT reach the module.

#### Scenario: The test reads the import IDs of a fixture
- **WHEN** `tests/test-tf-github-root.sh` plans a fixture with the entry `example-one` that holds `ruleset_id: 123456` and the entry `example-two` that holds none
- **THEN** the output `imports` holds the repository ID of each entry, and the ruleset ID `example-one:123456` for the first entry only

#### Scenario: The plan of a person imports the entry dotfiles
- **WHEN** a person runs `devops tf plan tf/github/dan-petty` after the owner moves `code_quality` of the live ruleset `main` of `dan-petty/dotfiles` to a ruleset `quality`
- **THEN** the plan prints `4 to import, 0 to add, 0 to change, 0 to destroy`
