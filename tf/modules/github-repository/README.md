# github-repository

The settings of one GitHub repository, on the provider
[integrations/github](https://github.com/integrations/terraform-provider-github) (MIT). The module
is the configuration of that provider and has no code of its own.

| Resource | Content |
| --- | --- |
| `github_repository` | The merge settings, the features, the description, the visibility and secret scanning with push protection. A new repository starts with a first commit on `main` (`auto_init`), and a public one with the MIT license. `prevent_destroy` is on, `archive_on_destroy` is off, and `ignore_changes` skips the deprecated field `ignore_vulnerability_alerts_during_read` and the two arguments that GitHub reads only at the creation, `auto_init` and `license_template`. |
| `github_repository_vulnerability_alerts` | The alerts of a vulnerable dependency. |
| `github_workflow_repository_permissions` | The permissions of the job token, and whether a workflow can approve a pull request. |
| `github_repository_ruleset` `main` | The rules deletion, non fast-forward, pull request, required status checks and code scanning. The rule of the status checks exists only when `required_checks` has a check. The rule of code scanning exists unless `code_scanning` is false. |
| `github_repository_environment` `release` | The environment, its branch policy `main` and the variable `RELEASE_APP_CLIENT_ID`. They exist only when `settings.release` is set. |
| `github_repository_pages` | The GitHub Pages site (`build_type`, `cname`, `https_enforced`, `source`). It exists only when `settings.pages` is set. `legacy` requires a `source`, and `workflow` refuses a `source`. |
| `github_repository_environment` `github_pages` | The `github-pages` environment and its branch policy `main`. They exist only when `settings.github_pages` is true. |
| `github_repository_collaborators` | The authoritative set of direct user collaborators (`username` and `permission`). It exists only when `settings.collaborators` is set. |

The ruleset has no `code_quality` rule and no `code_coverage` rule: the provider has no block for
either one (integrations/terraform-provider-github#3664). `devops tf converge` moves these rules to
a second ruleset `quality` before it applies, and the module does not manage `quality`. The module creates no secret and no
webhook, because the state would hold the secret value. An agent sets the
secret `RELEASE_APP_PRIVATE_KEY` of the environment `release` with `devops repos onboard`, with the
limit and the review that the README of `tf/github/dan-petty` gives. The module does not replace
`github/repository.yaml`, which stays the baseline of `devops repos onboard`.

## Consumers

- The root `tf/github/dan-petty` of this repository, which calls the module by a relative path.
- The private root of dan-petty/homelab, which pins the module at a release tag.
- Each other root module that manages a GitHub repository.

```hcl
module "github_repository" {
  source = "git::https://github.com/dan-petty/infra.git//tf/modules/github-repository?ref=vX.Y.Z"

  settings = {
    name        = "example-repository"
    description = "An example repository."
    release = {
      client_id = "Iv1.0123456789abcdef"
    }
  }
}
```

## Live rulesets

The defaults write the baseline of `github/repository.yaml`. A repository whose live ruleset `main`
differs from the baseline names the live values, so the first plan after an import shows no change
(ADR 0041 of dan-petty/devops-cli). Each field below maps to one argument of the provider.

| Field | Default | Provider argument |
| --- | --- | --- |
| `required_checks_any_source` | `[]` | A check in this list has no `integration_id` in `required_check`, so any source can report it. Each check must be in `required_checks`. |
| `ruleset_ref_include` | `["~DEFAULT_BRANCH"]` | `conditions.ref_name.include` |
| `ruleset_allowed_merge_methods` | the methods of the repository | `pull_request.allowed_merge_methods` |
| `ruleset_review_thread_resolution` | `false` | `pull_request.required_review_thread_resolution` |
| `ruleset_do_not_enforce_on_create` | `true` | `required_status_checks.do_not_enforce_on_create` |
| `code_scanning` | `true` | `false` removes the rule `required_code_scanning` |
| `code_scanning_alerts_threshold` | `errors` | `required_code_scanning_tool.alerts_threshold` |
| `code_scanning_security_alerts_threshold` | `high_or_higher` | `required_code_scanning_tool.security_alerts_threshold` |
| `homepage_url` | none | `github_repository.homepage_url` |
| `pages` | none | `github_repository_pages` (`build_type`, `cname`, `https_enforced`, `source`). `legacy` requires a `source`, and `workflow` refuses a `source`. |
| `github_pages` | none | `true` creates `github-pages` environment and branch policy `main` |
| `collaborators` | none | `github_repository_collaborators` (`user` blocks with `username` and `permission`) |

**A change of a Pages site can remove its custom domain.** When an apply changes `pages.https_enforced`
or `pages.build_type` and not `pages.cname`, the provider `integrations/github` 6.13.0 sends
`cname: null`, and GitHub removes the custom domain
([integrations/terraform-provider-github#3752](https://github.com/integrations/terraform-provider-github/issues/3752)).
The plan shows only the changed field. For a site with a `cname`, change these values in the Pages
settings of the repository first, and then the value in code, so that the plan changes nothing.

**Both environments set `wait_timer = 0`.** The provider `integrations/github` 6.13.0 returns from
the environment create without a read, so the state holds `wait_timer` null until the next refresh,
which stores `0`. The explicit `0` prevents a one-time drift of `wait_timer` on a newly created
environment (dan-petty/infra#622). Do not remove it.

The module cannot write a rule of required status checks with an empty list of checks: the provider
needs at least one `required_check` (dan-petty/infra#382). The live empty rule of `danielpetty.com`
was deleted, so a plan removes no rule.

```hcl
module "github_repository" {
  source = "git::https://github.com/dan-petty/infra.git//tf/modules/github-repository?ref=vX.Y.Z"

  settings = {
    name                             = "example-repository"
    required_checks                  = ["Build", "CodeQL"]
    required_checks_any_source       = ["CodeQL"]
    ruleset_ref_include              = ["refs/heads/main"]
    ruleset_allowed_merge_methods    = ["merge", "squash", "rebase"]
    ruleset_review_thread_resolution = true
    code_scanning_alerts_threshold   = "errors_and_warnings"
    homepage_url                     = "https://example.com/"
  }
}
```

The root module configures the `github` provider with its owner and pins the exact version. The
provider reads its token from `GITHUB_TOKEN`. A private repository on the GitHub Free plan has no
rulesets.

## Inputs

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `settings` | `object` | None | The settings of the repository. Only `name` is required. The variable documents each field, and each default is the baseline of `github/repository.yaml`. |

`settings.visibility` accepts `public` and `private` and defaults to `private`: a value of
`internal` fails the validation.

## Outputs

| Name | Description |
| --- | --- |
| `name` | The name of the repository. |
| `full_name` | The name of the repository with its owner. |
| `html_url` | The URL of the repository on GitHub. |
| `main_ruleset_id` | The ID of the ruleset `main`. |

## Test

`tofu test` in this folder runs `github-repository.tftest.hcl` offline with `mock_provider
"github"`: it needs no token and makes no GitHub request. `tofu init` downloads the provider from
the registry. The job `repository-checks` of CI runs `tests/test-github-repository-module.sh`,
which runs `tofu test` in this folder.
