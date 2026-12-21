variable "settings" {
  description = <<-EOT
    The settings of one GitHub repository. Each field after name is optional, and its default is the
    baseline of github/repository.yaml in this repository.

    - name: the name of the repository.
    - description: the description of the repository.
    - visibility: public or private.
    - has_issues, has_projects, has_wiki, has_discussions: the features of the repository.
    - allow_squash_merge, allow_merge_commit, allow_rebase_merge: the merge methods.
    - squash_merge_commit_title, squash_merge_commit_message: the squash commit text. PR_TITLE and
      PR_BODY make the pull request the commit message that release-please reads.
    - allow_auto_merge, allow_update_branch, delete_branch_on_merge: the pull request options.
    - secret_scanning, secret_scanning_push_protection: the secret scanning settings.
    - vulnerability_alerts: the alerts of a vulnerable dependency.
    - default_workflow_permissions: read or write, the permissions of the job token.
    - can_approve_pull_request_reviews: whether a workflow can approve a pull request.
    - required_checks: the contexts of the required status checks of the ruleset main. An empty
      list adds no rule. Each check comes from the integration required_check_integration_id.
    - required_check_integration_id: the ID of the integration that reports each check. 15368 is
      GitHub Actions.
    - required_checks_any_source: the contexts of required_checks that have no integration_id, so any
      source can report them. Each context must be in required_checks. The default is an empty list.
    - ruleset_ref_include: the refs that the ruleset main includes. ~DEFAULT_BRANCH is the default
      branch.
    - ruleset_allowed_merge_methods: the merge methods that the pull request rule allows (merge,
      squash, rebase). With no value, the rule allows the methods that the repository allows.
    - ruleset_review_thread_resolution: whether the pull request rule requires each review thread to
      be resolved.
    - ruleset_do_not_enforce_on_create: whether the status checks rule lets a branch or a repository
      be created when a check would stop it.
    - code_scanning: whether the ruleset has the CodeQL rule.
    - code_scanning_alerts_threshold: none, errors, errors_and_warnings or all.
    - code_scanning_security_alerts_threshold: none, critical, high_or_higher, medium_or_higher or
      all.
    - homepage_url: the URL of the page that describes the project. With no value, the module sets
      none.
    - release: when set, the module creates the environment release with the branch policy main
      and the variable RELEASE_APP_CLIENT_ID, which holds the client ID of the release App. The
      module creates no secret: an agent sets RELEASE_APP_PRIVATE_KEY with devops repos onboard.
    - pages: when set, the module creates the GitHub Pages site with build_type, optional cname
      and https_enforced, and source (branch and path). The build type legacy (the default)
      requires a source. The build type workflow refuses a source. For a site with a cname, do not
      let an apply change build_type or https_enforced: it removes the custom domain (README.md).
    - github_pages: when true, the module creates the environment github-pages with the branch
      policy main.
    - collaborators: when set, the module manages the authoritative direct user collaborators with
      username and permission (pull, triage, push, maintain, admin).
  EOT
  type = object({
    name                             = string
    description                      = optional(string, "")
    visibility                       = optional(string, "private")
    has_issues                       = optional(bool, true)
    has_projects                     = optional(bool, false)
    has_wiki                         = optional(bool, false)
    has_discussions                  = optional(bool, false)
    allow_squash_merge               = optional(bool, true)
    allow_merge_commit               = optional(bool, false)
    allow_rebase_merge               = optional(bool, false)
    squash_merge_commit_title        = optional(string, "PR_TITLE")
    squash_merge_commit_message      = optional(string, "PR_BODY")
    allow_auto_merge                 = optional(bool, true)
    allow_update_branch              = optional(bool, true)
    delete_branch_on_merge           = optional(bool, true)
    secret_scanning                  = optional(bool, true)
    secret_scanning_push_protection  = optional(bool, true)
    vulnerability_alerts             = optional(bool, true)
    default_workflow_permissions     = optional(string, "read")
    can_approve_pull_request_reviews = optional(bool, false)
    required_checks                  = optional(list(string), ["CI gate", "PR title / Semantic PR title"])
    required_check_integration_id    = optional(number, 15368)
    required_checks_any_source       = optional(list(string), [])
    ruleset_ref_include              = optional(list(string), ["~DEFAULT_BRANCH"])
    ruleset_allowed_merge_methods    = optional(list(string))
    ruleset_review_thread_resolution = optional(bool, false)
    ruleset_do_not_enforce_on_create = optional(bool, true)
    code_scanning                    = optional(bool, true)

    code_scanning_alerts_threshold          = optional(string, "errors")
    code_scanning_security_alerts_threshold = optional(string, "high_or_higher")

    homepage_url = optional(string)
    release = optional(object({
      client_id = string
    }))
    pages = optional(object({
      build_type     = optional(string)
      cname          = optional(string)
      https_enforced = optional(bool)
      source = optional(object({
        branch = string
        path   = optional(string, "/")
      }))
    }))
    github_pages = optional(bool)
    collaborators = optional(list(object({
      username   = string
      permission = string
    })))
  })

  validation {
    condition     = contains(["public", "private"], var.settings.visibility)
    error_message = "settings.visibility must be public or private."
  }

  validation {
    condition     = contains(["read", "write"], var.settings.default_workflow_permissions)
    error_message = "settings.default_workflow_permissions must be read or write."
  }

  validation {
    condition     = contains(["PR_TITLE", "COMMIT_OR_PR_TITLE"], var.settings.squash_merge_commit_title)
    error_message = "settings.squash_merge_commit_title must be PR_TITLE or COMMIT_OR_PR_TITLE."
  }

  validation {
    condition     = contains(["PR_BODY", "COMMIT_MESSAGES", "BLANK"], var.settings.squash_merge_commit_message)
    error_message = "settings.squash_merge_commit_message must be PR_BODY, COMMIT_MESSAGES or BLANK."
  }

  validation {
    condition     = var.settings.allow_squash_merge || var.settings.allow_merge_commit || var.settings.allow_rebase_merge
    error_message = "settings must allow at least one merge method."
  }

  validation {
    condition     = length(distinct(var.settings.required_checks)) == length(var.settings.required_checks)
    error_message = "settings.required_checks must not repeat a check."
  }

  validation {
    condition     = alltrue([for check in var.settings.required_checks_any_source : contains(var.settings.required_checks, check)])
    error_message = "settings.required_checks_any_source must name only checks of settings.required_checks."
  }

  validation {
    condition     = length(var.settings.ruleset_ref_include) > 0
    error_message = "settings.ruleset_ref_include must name at least one ref."
  }

  validation {
    condition     = var.settings.ruleset_allowed_merge_methods == null ? true : length(var.settings.ruleset_allowed_merge_methods) > 0 && alltrue([for method in var.settings.ruleset_allowed_merge_methods : contains(["merge", "squash", "rebase"], method)])
    error_message = "settings.ruleset_allowed_merge_methods must name at least one of merge, squash and rebase."
  }

  validation {
    condition     = contains(["none", "errors", "errors_and_warnings", "all"], var.settings.code_scanning_alerts_threshold)
    error_message = "settings.code_scanning_alerts_threshold must be none, errors, errors_and_warnings or all."
  }

  validation {
    condition     = contains(["none", "critical", "high_or_higher", "medium_or_higher", "all"], var.settings.code_scanning_security_alerts_threshold)
    error_message = "settings.code_scanning_security_alerts_threshold must be none, critical, high_or_higher, medium_or_higher or all."
  }

  validation {
    condition     = var.settings.pages == null ? true : (var.settings.pages.build_type == null ? true : contains(["legacy", "workflow"], var.settings.pages.build_type))
    error_message = "settings.pages.build_type must be legacy or workflow."
  }

  validation {
    condition     = var.settings.pages == null ? true : (var.settings.pages.source == null ? true : contains(["/", "/docs"], var.settings.pages.source.path))
    error_message = "settings.pages.source.path must be / or /docs."
  }

  validation {
    condition     = var.settings.pages == null ? true : (var.settings.pages.build_type == "workflow" ? var.settings.pages.source == null : true)
    error_message = "settings.pages.source must be unset when settings.pages.build_type is workflow."
  }

  validation {
    condition     = var.settings.pages == null ? true : (var.settings.pages.build_type == null || var.settings.pages.build_type == "legacy" ? var.settings.pages.source != null : true)
    error_message = "settings.pages.source is required when settings.pages.build_type is legacy or unset."
  }

  validation {
    condition     = var.settings.collaborators == null ? true : alltrue([for collaborator in var.settings.collaborators : contains(["pull", "triage", "push", "maintain", "admin"], collaborator.permission)])
    error_message = "Each collaborator permission must be pull, triage, push, maintain or admin."
  }

  validation {
    condition     = var.settings.collaborators == null ? true : length(distinct([for collaborator in var.settings.collaborators : collaborator.username])) == length(var.settings.collaborators)
    error_message = "settings.collaborators must not repeat a username."
  }
}
