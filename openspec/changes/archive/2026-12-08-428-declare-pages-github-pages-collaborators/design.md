# Design

## Decisions

- **Optional `pages`, `github_pages`, and `collaborators` inputs on `tf/modules/github-repository`**: All three default to `null`, using `count` so existing entries in `repositories.yaml` do not change.
- **Ignore `pages` on `github_repository.this`**: `integrations/github` v6.13.0 deprecates the inline `pages` block on `github_repository`. Adding `pages` to `ignore_changes` prevents plan drift while `github_repository_pages.this` manages the site. `https_enforced` is omitted on `devops-cli` because `devops-cli` has no custom domain.
- **Separate `github_pages` boolean input**: Creates `github_repository_environment.github_pages[0]` and `github_repository_environment_deployment_policy.github_pages_main[0]` for `main`, preserving existing `release` resource addresses without `moved` blocks.
- **Authoritative `github_repository_collaborators` resource**: Manages the full set of direct collaborators (`dan-petty` with `admin`, `dan-petty-bot` with `push`).
- **`github_pages_policy_id` key in `repositories.yaml`**: Mirrors `release_policy_id`. Dropped before passing `settings` to the module and enforced by an `output "imports"` precondition so missing policy IDs fail offline tests first.

## Rejected alternatives

- **Add `devops repos onboard` rows**: Rejected per ADR 0041; OpenTofu manages settings the provider supports.
- **Re-key environments into a single map**: Rejected because moving `release` addresses would require `moved` blocks in existing consumer states.
- **Additive `github_repository_collaborator` resources**: Rejected because removed collaborators would not be pruned and would drift from the baseline.
- **Set `https_enforced` on `devops-cli`**: Rejected because `github_repository_pages.https_enforced` requires a custom domain (`cname`), and `devops-cli` uses `dan-petty.github.io` with no custom domain.
