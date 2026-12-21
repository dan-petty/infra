# Design

## Context

See proposal.md - Why. The provider `integrations/github` v6.13.0 creates `github_repository_environment` without a read, while its read function stores `0` for `wait_timer` when no `wait_timer` protection rule exists. The module has two environment resources, `release` and `github_pages`. The module test uses `mock_provider "github"`, so `tofu test` plans each resource offline with no token.

## Goals / Non-Goals

**Goals:**
- Remove the one-time `wait_timer` drift after the module creates either environment.
- Prove in the offline `tofu test` that both planned environments hold `wait_timer = 0`.
- Record the provider behavior in the module README so a later edit does not drop the explicit `0`.

**Non-Goals:**
- Change any other environment setting or add a `wait_timer` input to `settings`.
- Fix or report the missing read in the upstream provider.
- Change the module interface for consumers.

## Decisions

- **Set `wait_timer = 0` in both `github_repository_environment` resources.** The provider read stores `nil` as `0` for the optional `schema.TypeInt` field, and `createUpdateEnvironmentData` sends no `wait_timer` for `0` because `d.GetOk("wait_timer")` is false for `0`. An explicit `0` therefore matches the refreshed state and keeps the create/update request unchanged. This is the workaround that the issue proposes and that the issue's alternatives check found no tool to replace.
- **Add the assertions to the existing `release_creates_the_environment` and `github_pages_creates_the_environment` runs.** Each run already sets up its environment and asserts its fields, and `mock_provider "github"` exposes the planned `wait_timer` with no network. A new dedicated run would duplicate the setup and leave the existing environment runs unasserted.
- **Document the reason in `tf/modules/github-repository/README.md`.** The README already records provider hazards for the module, such as the Pages custom-domain removal. An explicit `0` looks redundant without the provider line numbers, so a sentence next to the environment rows protects it from removal.

## Rejected alternatives

- **Leave `wait_timer` unset and rely on the converge retry.** The provider create returns with no read and the refresh stores `0`, which the issue records as a `wait_timer` difference on the first drift check and a converge stop with exit 1. That leaves the defect in place.
- **Add a `wait_timer` field to `settings`.** No consumer asks to configure a deployment timer; the issue only needs the default to match the refreshed state, and a new input widens the module interface without a user.
- **Report the missing read upstream and defer the fix to a provider release.** The issue reports that a narrow search found no open issue, and an external release would leave the drift in place now.

## Risks / Trade-offs

- **A later provider changes the `wait_timer` default or request handling.** The offline test asserts the planned value `0`, so a provider schema change that breaks the workaround fails `tests/test-github-repository-module.sh`; the workaround can then be removed when the upstream fix lands.
- **An explicit `0` could start sending `wait_timer` in a future provider.** `0` is accepted by the schema validation (`IntBetween(0, 43200)`) and is the default value, so the request would still express no timer.

## Migration Plan

The commit type `fix` makes release-please publish a patch release. Consumers update their module pin to the new tag through Renovate; the next plan of an existing environment keeps `wait_timer = 0` from the refresh, and a newly created environment plans `0`, so no state migration and no apply change are needed. A revert restores the old plan value with no state change.

## Open Questions

None.
