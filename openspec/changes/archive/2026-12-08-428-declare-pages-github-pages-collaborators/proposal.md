# Proposal: #428

## Why

`dan-petty/infra#385` declared and imported `devops-cli` in `tf/github/dan-petty`, holding its repository settings, vulnerability alerts, workflow permissions, `main` ruleset, and `release` environment (#428). The Pages site, the `github-pages` environment, and the direct collaborators of `devops-cli` exist only in GitHub, so an OpenTofu plan cannot detect drift on them and a transfer has no baseline.

## What Changes

- Add three optional inputs to `tf/modules/github-repository`: `pages` (creates `github_repository_pages` with `build_type`, optional `cname` and `https_enforced`, and optional `source`), `github_pages` (creates `github_repository_environment.github_pages[0]` and `github_repository_environment_deployment_policy.github_pages_main[0]` for branch `main`), and `collaborators` (creates authoritative `github_repository_collaborators` with user entries).
- Add `pages` to `ignore_changes` on `github_repository.this` so the deprecated `pages` block does not cause plan drift.
- Update `tf/github/dan-petty/main.tf` and `outputs.tf` to allow `pages`, `github_pages`, `github_pages_policy_id`, and `collaborators`, drop `github_pages_policy_id` before calling the module, enforce a `github_pages_policy_id` precondition when `github_pages` is true, and declare `import` blocks for all four new resources.
- Add the live Pages, `github-pages` (`github_pages_policy_id: 59384566`), and collaborator settings (`dan-petty` as `admin`, `dan-petty-bot` as `push`) to the `devops-cli` entry of `tf/github/dan-petty/repositories.yaml`.
- Update module and root READMEs and offline `tofu test` suites and fixtures.
- This change alters module and root behavior, so it includes spec deltas (`skip_specs: false`). It fits in one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `github-repository-module`: Add optional `pages`, `github_pages`, and `collaborators` inputs and ignore deprecated `pages` on `github_repository.this`.
- `tf-github-root`: Support `pages`, `github_pages`, `github_pages_policy_id`, and `collaborators` keys and import blocks in `tf/github/dan-petty`.

## Impact

- Module: `tf/modules/github-repository/{main.tf,variables.tf,README.md,github-repository.tftest.hcl}`.
- Root: `tf/github/dan-petty/{main.tf,outputs.tf,repositories.yaml,README.md,tests/repositories.tftest.hcl,tests/fixtures/}`.
- Specs: `openspec/specs/{github-repository-module,tf-github-root}/spec.md`.
- Live GitHub after merge: `devops tf converge tf/github/dan-petty` imports the four live resources for `devops-cli` with `0 to add, 0 to change, 0 to destroy`. Other entries omit the optional fields and do not change.

## Feasibility

- Live GitHub API reads confirmed on 2026-12-08:
  - `devops gh api repos/dan-petty/devops-cli/pages`: `build_type: "workflow"`, `source: {"branch": "main", "path": "/docs"}`, `cname: null`.
  - `devops gh api repos/dan-petty/devops-cli/environments/github-pages/deployment-branch-policies`: one policy `{"id": 59384566, "name": "main", "type": "branch"}`.
  - `devops gh api "repos/dan-petty/devops-cli/collaborators?affiliation=direct"`: `dan-petty` (`admin`) and `dan-petty-bot` (`write` -> `push`).
- `tofu providers schema -json` against `integrations/github` v6.13.0 confirmed `github_repository_pages` (`build_type`, `cname`, `https_enforced`, `source`), `github_repository_environment`, `github_repository_environment_deployment_policy`, and `github_repository_collaborators` (`user` block with `username` and `permission`).
- `tests/test-github-repository-module.sh` and `tests/test-tf-github-root.sh` confirm offline plans and validations with `mock_provider "github"`.

## Existing Tool Considered

OpenTofu v1.13.11 (MPL-2.0) and `integrations/github` v6.13.0 (MIT), already in use in `tf/github/dan-petty/versions.tf` (verdict `in-use` in #428). The provider ships `github_repository_pages`, `github_repository_environment`, `github_repository_environment_deployment_policy`, and `github_repository_collaborators`. No custom code is written; no internal code is deleted.
