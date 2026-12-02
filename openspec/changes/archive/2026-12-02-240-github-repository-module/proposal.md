# Proposal: add the github-repository OpenTofu module

## Why
ADR 0041 of dan-petty/devops-cli gives the GitHub repository settings to OpenTofu with the provider `integrations/github` 6.13.0 (#240). No module in this repository declares these settings. The private root of dan-petty/homelab pins such a module at a release tag.

## What Changes
- `tf/modules/github-repository`: one input `settings` with `optional()` defaults and `validation` blocks. The module creates `github_repository`, `github_repository_vulnerability_alerts`, `github_workflow_repository_permissions`, the ruleset `main` and, when `settings.release` is set, the environment `release` with its branch policy `main` and the variable `RELEASE_APP_CLIENT_ID`.
- `tf/modules/github-repository/github-repository.tftest.hcl`: an offline `tofu test` with `mock_provider "github"`.
- `tf/examples/github`: the example with `github.tfvars.example`, the exact provider pin 6.13.0 and its lock file.
- The module README, the rows of `tf/modules/README.md` and `tf/examples/README.md`, and the list of templates in `README.md`.

## Capabilities
### New Capabilities
- `github-repository-module`: the settings of one GitHub repository as an OpenTofu module.

## Impact
- A consumer pins the module at the next release tag that release-please publishes after the merge. That step needs no person.
- `github/repository.yaml` stays the baseline of `devops repos onboard`. The change does not edit it.
- The OpenTofu job of CI runs `tofu fmt -check`, tflint, `trivy config` and `tofu validate` on the module and the example. It does not run `tofu test`. A reusable workflow of dan-petty/github-workflows owns that job. The job `repository-checks` of `ci.yml` runs `tests/test-github-repository-module.sh`, which runs `tofu test` in the module.
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-02 with OpenTofu 1.13.11: `tofu init` resolves `integrations/github` 6.13.0, and `tofu providers schema -json` lists each resource of the module. The `rules` block of `github_repository_ruleset` has no `code_quality` block and no `code_coverage` block, so the module cannot set them (integrations/terraform-provider-github#3664, open). The example sets `visibility = "private"`, so `trivy config` reports no GIT-0001 finding and the change adds no entry to `tf/.trivyignore.yaml`.

## Existing Tool Considered
OpenTofu with the provider `integrations/github` 6.13.0 (MIT, maintained), in use. The module is the configuration of that tool and builds no tool. The change deletes no code.
