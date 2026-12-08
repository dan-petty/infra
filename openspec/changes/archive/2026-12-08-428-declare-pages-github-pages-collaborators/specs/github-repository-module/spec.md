## MODIFIED Requirements

### Requirement: The repository is kept
The module SHALL set `prevent_destroy = true` on the repository, SHALL NOT set `archive_on_destroy`, and SHALL ignore the changes of `ignore_vulnerability_alerts_during_read` and `pages`.

#### Scenario: The module files
- **WHEN** A maintainer reads `tf/modules/github-repository/main.tf`.
- **THEN** The block `lifecycle` of `github_repository` holds `prevent_destroy = true` and `ignore_changes` with `ignore_vulnerability_alerts_during_read` and `pages`, and the file has no `archive_on_destroy`.

## ADDED Requirements

### Requirement: Pages site is optional
The module SHALL create `github_repository_pages` only when `settings.pages` is set.

#### Scenario: Plan one repository with Pages and one without
- **WHEN** `tofu test` runs `tf/modules/github-repository/github-repository.tftest.hcl` with a run that sets `pages` and a run that sets none.
- **THEN** The test asserts one `github_repository_pages` resource for the first run, with the build type and source branch and path, and no such resource for the second run.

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
