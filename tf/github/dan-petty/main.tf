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
  # entry is the name. Add a field here when the module gets one. The fields ruleset_id,
  # release_policy_id and github_pages_policy_id are not settings: they hold the live IDs for the
  # import blocks below, and the call of the module drops them.
  allowed_keys = [
    "allow_auto_merge",
    "allow_merge_commit",
    "allow_rebase_merge",
    "allow_squash_merge",
    "allow_update_branch",
    "can_approve_pull_request_reviews",
    "code_scanning",
    "code_scanning_alerts_threshold",
    "code_scanning_security_alerts_threshold",
    "collaborators",
    "default_workflow_permissions",
    "delete_branch_on_merge",
    "description",
    "github_pages",
    "github_pages_policy_id",
    "has_discussions",
    "has_issues",
    "has_projects",
    "has_wiki",
    "homepage_url",
    "pages",
    "release",
    "release_policy_id",
    "required_check_integration_id",
    "required_checks",
    "required_checks_any_source",
    "ruleset_allowed_merge_methods",
    "ruleset_do_not_enforce_on_create",
    "ruleset_id",
    "ruleset_ref_include",
    "ruleset_review_thread_resolution",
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

  settings = merge({ name = each.key }, { for field, value in each.value : field => value if !contains(["ruleset_id", "release_policy_id", "github_pages_policy_id"], field) })
}

locals {
  # The IDs that the import blocks read. Each entry imports its repository. An entry with a
  # ruleset_id also imports its ruleset main, with the ID `<repository>:<ruleset_id>`. An entry with
  # a release also imports its environment, its branch policy and its variable. The ID of the
  # branch policy is `<repository>:release:<release_policy_id>`, and a missing release_policy_id
  # gives a null ID that the precondition of the output imports rejects.
  imports = {
    for name, entry in local.entries : name => {
      repository = name
      ruleset    = try(entry.ruleset_id, null) == null ? null : "${name}:${entry.ruleset_id}"
      release = try(entry.release, null) == null ? null : {
        environment = "${name}:release"
        policy      = try(entry.release_policy_id, null) == null ? null : "${name}:release:${entry.release_policy_id}"
        variable    = "${name}:release:RELEASE_APP_CLIENT_ID"
      }
      pages = try(entry.pages, null) == null ? null : name
      github_pages = coalesce(try(entry.github_pages, null), false) ? {
        environment = "${name}:github-pages"
        policy      = try(entry.github_pages_policy_id, null) == null ? null : "${name}:github-pages:${entry.github_pages_policy_id}"
      } : null
      collaborators = try(entry.collaborators, null) == null ? null : name
    }
  }
}

# The import blocks bring each live repository into the state with no change on GitHub. An import
# block for a resource that the state holds does nothing, so the blocks stay in the code, and a
# plan after a loss of the state imports again. An entry with a `release` also imports its
# environment, its branch policy and its variable.
# The variable import_existing is true by default. A test sets it to false, because OpenTofu 1.13.11
# crashes on an import block under a mock provider (variables.tf).
import {
  for_each = var.import_existing ? local.imports : {}

  to = module.repository[each.key].github_repository.this
  id = each.value.repository
}

import {
  for_each = var.import_existing ? local.imports : {}

  to = module.repository[each.key].github_repository_vulnerability_alerts.this
  id = each.value.repository
}

import {
  for_each = var.import_existing ? local.imports : {}

  to = module.repository[each.key].github_workflow_repository_permissions.this
  id = each.value.repository
}

import {
  for_each = var.import_existing ? { for name, import_ids in local.imports : name => import_ids if import_ids.ruleset != null } : {}

  to = module.repository[each.key].github_repository_ruleset.main
  id = each.value.ruleset
}

import {
  for_each = var.import_existing ? { for name, import_ids in local.imports : name => import_ids.release if import_ids.release != null } : {}

  to = module.repository[each.key].github_repository_environment.release[0]
  id = each.value.environment
}

import {
  for_each = var.import_existing ? { for name, import_ids in local.imports : name => import_ids.release if import_ids.release != null } : {}

  to = module.repository[each.key].github_repository_environment_deployment_policy.release_main[0]
  id = each.value.policy
}

import {
  for_each = var.import_existing ? { for name, import_ids in local.imports : name => import_ids.release if import_ids.release != null } : {}

  to = module.repository[each.key].github_actions_environment_variable.release_app_client_id[0]
  id = each.value.variable
}

import {
  for_each = var.import_existing ? { for name, import_ids in local.imports : name => import_ids.pages if import_ids.pages != null } : {}

  to = module.repository[each.key].github_repository_pages.this[0]
  id = each.value
}

import {
  for_each = var.import_existing ? { for name, import_ids in local.imports : name => import_ids.github_pages if import_ids.github_pages != null } : {}

  to = module.repository[each.key].github_repository_environment.github_pages[0]
  id = each.value.environment
}

import {
  for_each = var.import_existing ? { for name, import_ids in local.imports : name => import_ids.github_pages if import_ids.github_pages != null } : {}

  to = module.repository[each.key].github_repository_environment_deployment_policy.github_pages_main[0]
  id = each.value.policy
}

import {
  for_each = var.import_existing ? { for name, import_ids in local.imports : name => import_ids.collaborators if import_ids.collaborators != null } : {}

  to = module.repository[each.key].github_repository_collaborators.this[0]
  id = each.value
}

# Read active rules on main of devops-cli so a deleted or inactive quality ruleset fails the plan.
# The provider has no block for code_quality or code_coverage (integrations/terraform-provider-github#3664).
data "github_rest_api" "devops_cli_main_rules" {
  endpoint = "repos/dan-petty/devops-cli/rules/branches/main?per_page=100"

  lifecycle {
    postcondition {
      condition = alltrue([
        contains([for rule in jsondecode(self.body) : rule.type], "code_quality"),
        contains([for rule in jsondecode(self.body) : rule.type], "code_coverage"),
      ])
      error_message = "Active branch rules of dan-petty/devops-cli main must hold both code_quality and code_coverage."
    }
  }
}
