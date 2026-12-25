# Spec delta: github-repository-module

## MODIFIED Requirements

### Requirement: The repository is kept
The module SHALL set `prevent_destroy = true` on the repository, SHALL NOT set `archive_on_destroy`, and SHALL ignore the changes of `ignore_vulnerability_alerts_during_read`, `pages`, `auto_init` and `license_template`.

#### Scenario: The module files
- **WHEN** A maintainer reads `tf/modules/github-repository/main.tf`.
- **THEN** The block `lifecycle` of `github_repository` holds `prevent_destroy = true` and `ignore_changes` with `ignore_vulnerability_alerts_during_read`, `pages`, `auto_init` and `license_template`, and the file has no `archive_on_destroy`.

#### Scenario: A repository that exists
- **WHEN** A root plans the module for a repository that it imported.
- **THEN** The plan shows no change of `auto_init` and of `license_template`.

## ADDED Requirements

### Requirement: A new repository starts with a first commit
The module SHALL create a repository with `auto_init = true`, and with `license_template = "mit"` when `visibility` is `public`.

#### Scenario: A public repository
- **WHEN** `tofu test` plans the module with `visibility = "public"`.
- **THEN** The repository has `auto_init` true and the license template `mit`.

#### Scenario: A private repository
- **WHEN** `tofu test` plans the module with `visibility = "private"`.
- **THEN** The repository has `auto_init` true and no license template.
