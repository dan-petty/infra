## Purpose

The settings of one GitHub repository are an OpenTofu module, so a consumer pins one release tag and each repository gets the same merge settings, ruleset and release environment.

## Requirements

### Requirement: The module takes one input
The module `tf/modules/github-repository` SHALL declare one input `settings` of type `object` with `optional()` defaults and `validation` blocks, and SHALL declare the provider `integrations/github` with a lower bound only.

#### Scenario: The settings hold a name only
- **WHEN** `tofu test` plans the module with a `settings` object that holds only `name`.
- **THEN** The plan holds the repository, its vulnerability alerts, its workflow permissions and the ruleset `main`, and holds no environment.

### Requirement: The visibility is public or private
The input `settings` MUST fail its validation when `visibility` is not `public` or `private`.

#### Scenario: The internal visibility
- **WHEN** `tofu test` plans the module with `visibility = "internal"`.
- **THEN** The run fails on the validation of `settings`.

### Requirement: The repository is kept
The module SHALL set `prevent_destroy = true` on the repository, SHALL NOT set `archive_on_destroy`, and SHALL ignore the changes of `ignore_vulnerability_alerts_during_read`, `pages`, `auto_init` and `license_template`.

#### Scenario: The module files
- **WHEN** A maintainer reads `tf/modules/github-repository/main.tf`.
- **THEN** The block `lifecycle` of `github_repository` holds `prevent_destroy = true` and `ignore_changes` with `ignore_vulnerability_alerts_during_read`, `pages`, `auto_init` and `license_template`, and the file has no `archive_on_destroy`.

#### Scenario: A repository that exists
- **WHEN** A root plans the module for a repository that it imported.
- **THEN** The plan shows no change of `auto_init` and of `license_template`.

### Requirement: The main ruleset
The module SHALL create the ruleset `main` with the deletion, non fast-forward, pull request and code scanning rules, and MUST NOT set a `code_quality` rule or a `code_coverage` rule.

#### Scenario: The planned ruleset
- **WHEN** `tofu test` plans the module with `settings` that holds a name only.
- **THEN** The ruleset `main` holds the deletion, non fast-forward, pull request, code scanning and required status checks rules.

### Requirement: The status checks need a check
The module SHALL add the required status checks rule only when `required_checks` holds a check.

#### Scenario: The empty check list
- **WHEN** `tofu test` plans the module with `required_checks = []`.
- **THEN** The ruleset `main` holds no required status checks rule.

### Requirement: The release environment is optional
The module SHALL create the environment `release`, its branch policy `main` and the variable `RELEASE_APP_CLIENT_ID` only when `settings.release` is set.

#### Scenario: The release environment
- **WHEN** `tofu test` plans the module with `settings.release` set.
- **THEN** The plan holds the environment `release`, the branch policy `main` and the variable `RELEASE_APP_CLIENT_ID` with the client ID of `settings.release`.

### Requirement: No secret and no webhook
The module MUST NOT create a secret resource and MUST NOT create a webhook.

#### Scenario: The module files
- **WHEN** A maintainer searches `tf/modules/github-repository` for `github_actions_secret`, `github_actions_environment_secret` and `github_repository_webhook`.
- **THEN** The search finds no line.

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

### Requirement: Pages site is optional
The module SHALL create `github_repository_pages` only when `settings.pages` is set.

#### Scenario: Plan one repository with Pages and one without
- **WHEN** `tofu test` runs `tf/modules/github-repository/github-repository.tftest.hcl` with a run that sets `pages` and a run that sets none.
- **THEN** The test asserts one `github_repository_pages` resource for the first run, with the build type, and no such resource for the second run. A `legacy` run asserts the source branch and path. A `workflow` run asserts no source.

#### Scenario: Refuse a Pages source that the provider refuses
- **WHEN** `tofu test` runs a run with `build_type` `workflow` and a `source`, and a run with `build_type` `legacy` and no `source`.
- **THEN** Each run fails the validation of `settings`.

### Requirement: github-pages environment is optional
The module SHALL create the `github-pages` environment and its `main` deployment branch policy only when `settings.github_pages` is true.

#### Scenario: Plan one repository with the github-pages environment
- **WHEN** `tofu test` runs `tf/modules/github-repository/github-repository.tftest.hcl` with a run that sets `github_pages = true` and a run that sets none.
- **THEN** The test asserts one `github_repository_environment` named `github-pages` with one `github_repository_environment_deployment_policy` for `main`, and no such resource for the second run.

### Requirement: Direct collaborators are optional
The module SHALL create `github_repository_collaborators` only when `settings.collaborators` is set.

#### Scenario: Plan one repository with collaborators
- **WHEN** `tofu test` runs `tf/modules/github-repository/github-repository.tftest.hcl` with a run that sets `collaborators` with two entries and a run that sets none.
- **THEN** The test asserts one `github_repository_collaborators` resource with both entries, and no such resource for the second run.

### Requirement: The environments set wait_timer to zero
The module SHALL set `wait_timer = 0` in both `github_repository_environment` resources, `release` and `github_pages`, so a planned environment matches the `wait_timer` value that the provider refresh stores.

#### Scenario: The release environment plans wait_timer zero
- **WHEN** `tofu test` runs `tf/modules/github-repository/github-repository.tftest.hcl` with `settings.release` set.
- **THEN** The run asserts `github_repository_environment.release[0].wait_timer == 0`.

#### Scenario: The github-pages environment plans wait_timer zero
- **WHEN** `tofu test` runs `tf/modules/github-repository/github-repository.tftest.hcl` with `settings.github_pages = true`.
- **THEN** The run asserts `github_repository_environment.github_pages[0].wait_timer == 0`.

### Requirement: A new repository starts with a first commit
The module SHALL create a repository with `auto_init = true`, and with `license_template = "mit"` when `visibility` is `public`.

#### Scenario: A public repository
- **WHEN** `tofu test` plans the module with `visibility = "public"`.
- **THEN** The repository has `auto_init` true and the license template `mit`.

#### Scenario: A private repository
- **WHEN** `tofu test` plans the module with `visibility = "private"`.
- **THEN** The repository has `auto_init` true and no license template.
