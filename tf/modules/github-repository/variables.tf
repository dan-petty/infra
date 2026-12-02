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
    - release: when set, the module creates the environment release with the branch policy main
      and the variable RELEASE_APP_CLIENT_ID, which holds the client ID of the release App. The
      module creates no secret: a person or a command sets RELEASE_APP_PRIVATE_KEY.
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
    release = optional(object({
      client_id = string
    }))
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
}
