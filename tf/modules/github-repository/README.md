# github-repository

The settings of one GitHub repository, on the provider
[integrations/github](https://github.com/integrations/terraform-provider-github) (MIT). The module
is the configuration of that provider and has no code of its own.

| Resource | Content |
| --- | --- |
| `github_repository` | The merge settings, the features, the description, the visibility and secret scanning with push protection. `prevent_destroy` is on, `archive_on_destroy` is off, and `ignore_changes` skips the deprecated field `ignore_vulnerability_alerts_during_read`. |
| `github_repository_vulnerability_alerts` | The alerts of a vulnerable dependency. |
| `github_workflow_repository_permissions` | The permissions of the job token, and whether a workflow can approve a pull request. |
| `github_repository_ruleset` `main` | The rules deletion, non fast-forward, pull request, required status checks and code scanning. The rule of the status checks exists only when `required_checks` has a check. |
| `github_repository_environment` `release` | The environment, its branch policy `main` and the variable `RELEASE_APP_CLIENT_ID`. They exist only when `settings.release` is set. |

The ruleset has no `code_quality` rule and no `code_coverage` rule: the provider has no block for
either one (integrations/terraform-provider-github#3664). The module creates no secret and no
webhook, because the state would hold the secret value. A person or `devops repos onboard` sets the
secret `RELEASE_APP_PRIVATE_KEY` of the environment `release`. The module does not replace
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
