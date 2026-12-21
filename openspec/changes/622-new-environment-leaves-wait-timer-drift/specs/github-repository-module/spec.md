## ADDED Requirements

### Requirement: The environments set wait_timer to zero
The module SHALL set `wait_timer = 0` in both `github_repository_environment` resources, `release` and `github_pages`, so a planned environment matches the `wait_timer` value that the provider refresh stores.

#### Scenario: The release environment plans wait_timer zero
- **WHEN** `tofu test` runs `tf/modules/github-repository/github-repository.tftest.hcl` with `settings.release` set.
- **THEN** The run asserts `github_repository_environment.release[0].wait_timer == 0`.

#### Scenario: The github-pages environment plans wait_timer zero
- **WHEN** `tofu test` runs `tf/modules/github-repository/github-repository.tftest.hcl` with `settings.github_pages = true`.
- **THEN** The run asserts `github_repository_environment.github_pages[0].wait_timer == 0`.
