# Tasks

## 1. Add the wait_timer assertions and set the value

Kind: behavior. Reads: `tf/modules/github-repository/main.tf`, `tf/modules/github-repository/github-repository.tftest.hcl`. Changes: `tf/modules/github-repository/github-repository.tftest.hcl`, `tf/modules/github-repository/main.tf`.

- [ ] 1.1 In `tf/modules/github-repository/github-repository.tftest.hcl`, add to the run `release_creates_the_environment` an assertion that `github_repository_environment.release[0].wait_timer == 0`, and add to the run `github_pages_creates_the_environment` an assertion that `github_repository_environment.github_pages[0].wait_timer == 0`. Give each assertion an `error_message` that names the environment and `wait_timer = 0`.
  - Verification: `$ tests/test-github-repository-module.sh` fails on both new assertions before the module change.
- [ ] 1.2 In `tf/modules/github-repository/main.tf`, set `wait_timer = 0` in the `github_repository_environment` resources `release` and `github_pages`, with a comment that the provider create leaves `wait_timer` null and its read stores `0`.
  - Verification: `$ tests/test-github-repository-module.sh` passes all runs.

## 2. Document the workaround in the module README

Kind: documents. Reads: `tf/modules/github-repository/README.md`, `tf/modules/github-repository/main.tf`. Changes: `tf/modules/github-repository/README.md`.

- [ ] 2.1 In `tf/modules/github-repository/README.md`, state that both environment resources set `wait_timer = 0` because provider `integrations/github` v6.13.0 returns from the environment create without a read and its refresh stores `0`, so the explicit value prevents a one-time drift after create.
  - Verification: `$ grep -n "wait_timer" tf/modules/github-repository/README.md` prints the new sentence.

## Workflow follow-up

- Pending an agent: after the release tag with this change is published and dan-petty/homelab pins it, run `devops tf converge` for `tf/github/dan-petty` and then `tofu plan` in `tf/github/dan-petty` within 14 days of the release; the review agent posts one comment with the result and expects two converge runs with no retry and a plan with no change.
