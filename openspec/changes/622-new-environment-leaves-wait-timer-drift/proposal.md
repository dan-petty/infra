# Proposal

## Why

The module `tf/modules/github-repository` creates the environments `release` and `github-pages`, and the first drift check after the apply reports a difference on `wait_timer`, although no setting differs (#622). `devops tf converge` stops at its drift check with exit 1 and uses its one retry only to refresh the state. Provider `integrations/github` v6.13.0 returns from the environment create without a read and stores `0` on the next refresh, so a newly created environment drifts once.

## What Changes

- Set `wait_timer = 0` in the two `github_repository_environment` resources `release` and `github_pages` of `tf/modules/github-repository/main.tf`, so the planned value matches the value that the provider refresh stores.
- Add an assertion to the offline `tofu test` runs of the two environments in `tf/modules/github-repository/github-repository.tftest.hcl` that each planned environment has `wait_timer = 0`.
- Document in `tf/modules/github-repository/README.md` that both environments set `wait_timer = 0` to avoid the one-time drift after create.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `github-repository-module`: add the requirement that both environment resources set `wait_timer = 0` so a planned environment matches the refreshed state.

## Impact

- Code: `tf/modules/github-repository/main.tf`
- Tests: `tf/modules/github-repository/github-repository.tftest.hcl`
- Documents: `tf/modules/github-repository/README.md`

## Feasibility

**Premise verdict:** holds

- The provider source at tag v6.13.0 (`https://raw.githubusercontent.com/integrations/terraform-provider-github/v6.13.0/github/resource_github_repository_environment.go`) confirms the cause. `resourceGithubRepositoryEnvironmentCreate` sends the create/update request and returns with no read (lines 173-203). `resourceGithubRepositoryEnvironmentRead` calls `d.Set("wait_timer", nil)` (line 228). The schema declares `wait_timer` as an optional `schema.TypeInt` (lines 58-63), so the SDK stores `nil` as `0`. `createUpdateEnvironmentData` sends no `wait_timer` for `0`, because `d.GetOk("wait_timer")` is false for `0` (line 361).
- The module `tf/modules/github-repository/main.tf` holds exactly two `github_repository_environment` resources, `release` at line 119 and `github_pages` at line 167, and neither sets `wait_timer`.
- The offline test runs on the base tree: `tests/test-github-repository-module.sh` with OpenTofu v1.13.11 and the module's `mock_provider "github"` passes all 36 runs with no token and no GitHub request, so the new assertions can prove the planned value offline.
- The issue reports the live evidence from the converge of `tf/github/dan-petty` on 2026-12-21: the apply created the environment `release`, the drift check reported `wait_timer`, and a `tofu plan` at the same time reported `No changes`.

## Existing Tool Considered

The provider `integrations/github` v6.13.0 is the open, maintained library that owns the resource, and the issue reports that one narrow search found no open issue or fix for the missing read after create. The change uses the module workaround: an explicit `wait_timer = 0` in the two environment resources, at a written cost of about 1,000 tokens and 10 minutes to edit and test. The workaround adds no separate code to maintain, and the change deletes no internal code.

## Dependencies

None.
