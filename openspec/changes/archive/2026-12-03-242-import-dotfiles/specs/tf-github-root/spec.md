## MODIFIED Requirements

### Requirement: The OpenTofu root of the owner account
The repository SHALL hold the root `tf/github/dan-petty` with OpenTofu and `integrations/github` 6.13.0 at exact versions, a `.terraform.lock.hcl`, the `kubernetes` backend with the namespace `tofu-state` and `secret_suffix = "github-dan-petty"`, a call of the module `github-repository` by a relative path, and `repositories.yaml` with the entries of the imported repositories.

#### Scenario: The checks of the new root pass
- **WHEN** the job `tofu` of `ci.yml` runs `tofu fmt -check -recursive tf/` and `tflint --recursive --config "$PWD/.tflint.hcl"`, and in `tf/github/dan-petty` runs `trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' tf/github/dan-petty`, then `tofu init -backend=false -lockfile=readonly` and `tofu validate`
- **THEN** each command exits 0, the format check lists no file, the trivy scan reports no finding, and the init reads the lock file with no change

## ADDED Requirements

### Requirement: Import blocks bring each entry into the state
The root SHALL hold `import` blocks with `for_each` over the entries. Each entry MUST import its repository, its vulnerability alerts setting and its workflow permissions with the ID `<repository>`, and an entry with a `ruleset_id` MUST also import its ruleset `main` with the ID `<repository>:<ruleset_id>`. The key `ruleset_id` MUST NOT reach the module.

#### Scenario: The test reads the import IDs of a fixture
- **WHEN** `tests/test-tf-github-root.sh` plans a fixture with the entry `example-one` that holds `ruleset_id: 123456` and the entry `example-two` that holds none
- **THEN** the output `imports` holds the repository ID of each entry, and the ruleset ID `example-one:123456` for the first entry only

#### Scenario: The plan of a person imports the entry dotfiles
- **WHEN** a person runs `devops tf plan tf/github/dan-petty` after the owner moves `code_quality` of the live ruleset `main` of `dan-petty/dotfiles` to a ruleset `quality`
- **THEN** the plan prints `4 to import, 0 to add, 0 to change, 0 to destroy`
