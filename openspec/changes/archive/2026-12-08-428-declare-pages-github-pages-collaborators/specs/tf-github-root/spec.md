## ADDED Requirements

### Requirement: Pages, github-pages and collaborator imports follow an entry
An entry with `pages` MUST import `github_repository_pages` (`<repository>`), an entry with `github_pages: true` MUST import `github-pages` and its policy (`<repository>:github-pages:<github_pages_policy_id>`), and an entry with `collaborators` MUST import `github_repository_collaborators` (`<repository>`). The plan MUST fail when `github_pages: true` lacks `github_pages_policy_id`.

#### Scenario: The test reads the Pages, github-pages and collaborator IDs
- **WHEN** `tests/test-tf-github-root.sh` plans a fixture with an entry that sets `pages`, `github_pages: true`, `github_pages_policy_id` and `collaborators`, and an entry that sets none
- **THEN** the output `imports` holds the Pages, `github-pages` environment and policy, and collaborator IDs for the first entry only

#### Scenario: A github-pages environment with no policy ID fails the plan
- **WHEN** `tests/test-tf-github-root.sh` plans a fixture with an entry that holds `github_pages: true` and no `github_pages_policy_id`
- **THEN** the plan fails on the output `imports`
