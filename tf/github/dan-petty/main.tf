# The settings of each public repository of the owner account. Each key of repositories.yaml is
# the name of a repository, and its value holds the optional fields of the module. The github
# provider reads its token from GITHUB_TOKEN in the environment of the owner.
provider "github" {
  owner = "dan-petty"
}

locals {
  # The raw value of the file. The conversion to the type of the module drops a key that the type
  # does not name, so the precondition of the output reads this value, not the typed settings.
  entries = yamldecode(file("${path.module}/${var.repositories_file}"))

  # The fields of the variable settings of tf/modules/github-repository, except name: the key of the
  # entry is the name. Add a field here when the module gets one.
  allowed_keys = [
    "allow_auto_merge",
    "allow_merge_commit",
    "allow_rebase_merge",
    "allow_squash_merge",
    "allow_update_branch",
    "can_approve_pull_request_reviews",
    "default_workflow_permissions",
    "delete_branch_on_merge",
    "description",
    "has_discussions",
    "has_issues",
    "has_projects",
    "has_wiki",
    "release",
    "required_check_integration_id",
    "required_checks",
    "secret_scanning",
    "secret_scanning_push_protection",
    "squash_merge_commit_message",
    "squash_merge_commit_title",
    "visibility",
    "vulnerability_alerts",
  ]

  unknown_keys = {
    for name, entry in local.entries : name => sort(tolist(setsubtract(keys(entry), local.allowed_keys)))
    if length(setsubtract(keys(entry), local.allowed_keys)) > 0
  }
}

module "repository" {
  source   = "../../modules/github-repository"
  for_each = local.entries

  settings = merge({ name = each.key }, each.value)
}
