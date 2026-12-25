# The settings of one GitHub repository, as the provider integrations/github declares them. The
# module creates no secret and no webhook: the state would hold a secret value.
resource "github_repository" "this" {
  name        = var.settings.name
  description = var.settings.description
  visibility  = var.settings.visibility

  homepage_url = var.settings.homepage_url

  # GitHub reads both arguments only when it creates the repository. The first commit gives it the
  # branch main, which the environments, the template pull request and the first clone need.
  auto_init        = true
  license_template = var.settings.visibility == "public" ? "mit" : null

  has_issues      = var.settings.has_issues
  has_projects    = var.settings.has_projects
  has_wiki        = var.settings.has_wiki
  has_discussions = var.settings.has_discussions

  allow_squash_merge          = var.settings.allow_squash_merge
  allow_merge_commit          = var.settings.allow_merge_commit
  allow_rebase_merge          = var.settings.allow_rebase_merge
  squash_merge_commit_title   = var.settings.squash_merge_commit_title
  squash_merge_commit_message = var.settings.squash_merge_commit_message
  allow_auto_merge            = var.settings.allow_auto_merge
  allow_update_branch         = var.settings.allow_update_branch
  delete_branch_on_merge      = var.settings.delete_branch_on_merge

  security_and_analysis {
    secret_scanning {
      status = var.settings.secret_scanning ? "enabled" : "disabled"
    }
    secret_scanning_push_protection {
      status = var.settings.secret_scanning_push_protection ? "enabled" : "disabled"
    }
  }

  # The module never archives a repository on destroy, and a plan that destroys one fails.
  lifecycle {
    prevent_destroy = true
    # The provider reads this deprecated field and reports a change that the module cannot set.
    # The module manages GitHub Pages through github_repository_pages, not the deprecated block.
    # The provider never reads auto_init and license_template back, so an imported repository would
    # show a change of both in each plan.
    ignore_changes = [ignore_vulnerability_alerts_during_read, pages, auto_init, license_template]
  }
}

resource "github_repository_vulnerability_alerts" "this" {
  repository = github_repository.this.name
  enabled    = var.settings.vulnerability_alerts
}

resource "github_workflow_repository_permissions" "this" {
  repository                       = github_repository.this.name
  default_workflow_permissions     = var.settings.default_workflow_permissions
  can_approve_pull_request_reviews = var.settings.can_approve_pull_request_reviews
}

# The ruleset has no code_quality rule and no code_coverage rule: the provider has no block for
# either one (integrations/terraform-provider-github#3664).
resource "github_repository_ruleset" "main" {
  repository  = github_repository.this.name
  name        = "main"
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = var.settings.ruleset_ref_include
      exclude = []
    }
  }

  rules {
    deletion         = true
    non_fast_forward = true

    pull_request {
      allowed_merge_methods = coalesce(var.settings.ruleset_allowed_merge_methods, compact([
        var.settings.allow_squash_merge ? "squash" : "",
        var.settings.allow_merge_commit ? "merge" : "",
        var.settings.allow_rebase_merge ? "rebase" : "",
      ]))
      dismiss_stale_reviews_on_push     = false
      require_code_owner_review         = false
      require_last_push_approval        = false
      required_approving_review_count   = 0
      required_review_thread_resolution = var.settings.ruleset_review_thread_resolution
    }

    dynamic "required_status_checks" {
      for_each = length(var.settings.required_checks) > 0 ? [var.settings.required_checks] : []

      content {
        do_not_enforce_on_create             = var.settings.ruleset_do_not_enforce_on_create
        strict_required_status_checks_policy = false

        dynamic "required_check" {
          for_each = required_status_checks.value

          content {
            context        = required_check.value
            integration_id = contains(var.settings.required_checks_any_source, required_check.value) ? null : var.settings.required_check_integration_id
          }
        }
      }
    }

    dynamic "required_code_scanning" {
      for_each = var.settings.code_scanning ? [1] : []

      content {
        required_code_scanning_tool {
          tool                      = "CodeQL"
          alerts_threshold          = var.settings.code_scanning_alerts_threshold
          security_alerts_threshold = var.settings.code_scanning_security_alerts_threshold
        }
      }
    }
  }
}

# The environment release holds the credentials of the release App, and only the branch main
# deploys to it.
resource "github_repository_environment" "release" {
  count = var.settings.release == null ? 0 : 1

  repository  = github_repository.this.name
  environment = "release"

  # The provider create returns with no read, so the state holds wait_timer = null, and its read
  # stores 0. An explicit 0 matches the refreshed state and removes the drift after create
  # (integrations/github v6.13.0).
  wait_timer = 0

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "release_main" {
  count = var.settings.release == null ? 0 : 1

  repository     = github_repository.this.name
  environment    = github_repository_environment.release[0].environment
  branch_pattern = "main"
}

resource "github_actions_environment_variable" "release_app_client_id" {
  count = var.settings.release == null ? 0 : 1

  repository    = github_repository.this.name
  environment   = github_repository_environment.release[0].environment
  variable_name = "RELEASE_APP_CLIENT_ID"
  value         = var.settings.release.client_id
}

resource "github_repository_pages" "this" {
  count = var.settings.pages == null ? 0 : 1

  repository     = github_repository.this.name
  build_type     = var.settings.pages.build_type
  cname          = var.settings.pages.cname
  https_enforced = var.settings.pages.https_enforced

  dynamic "source" {
    for_each = var.settings.pages.source == null ? [] : [var.settings.pages.source]

    content {
      branch = source.value.branch
      path   = source.value.path
    }
  }
}

# Only the branch main deploys to the environment github-pages.
resource "github_repository_environment" "github_pages" {
  count = coalesce(var.settings.github_pages, false) ? 1 : 0

  repository  = github_repository.this.name
  environment = "github-pages"

  # The provider create returns with no read, so the state holds wait_timer = null, and its read
  # stores 0. An explicit 0 matches the refreshed state and removes the drift after create
  # (integrations/github v6.13.0).
  wait_timer = 0

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "github_pages_main" {
  count = coalesce(var.settings.github_pages, false) ? 1 : 0

  repository     = github_repository.this.name
  environment    = github_repository_environment.github_pages[0].environment
  branch_pattern = "main"
}

# Authoritative set of direct user collaborators; any unlisted collaborator is removed.
resource "github_repository_collaborators" "this" {
  count = var.settings.collaborators == null ? 0 : 1

  repository = github_repository.this.name

  dynamic "user" {
    for_each = var.settings.collaborators

    content {
      username   = user.value.username
      permission = user.value.permission
    }
  }
}
