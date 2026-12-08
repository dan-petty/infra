output "repositories" {
  description = "The full name of each repository of the file of the entries."
  value       = { for name, repository in module.repository : name => repository.full_name }

  # A failed precondition stops the plan. The conversion of an entry to the type of the module
  # drops a key that the type does not name, and a check block only warns.
  precondition {
    condition     = length(local.unknown_keys) == 0
    error_message = "An entry of ${var.repositories_file} holds a key that the schema does not name: ${jsonencode(local.unknown_keys)}. The schema names these keys: ${join(", ", local.allowed_keys)}."
  }
}

output "unknown_keys" {
  description = "The keys of each entry that the schema does not name. The output repositories fails the plan when this value holds a key."
  value       = local.unknown_keys
}

output "imports" {
  description = "The IDs of the import blocks for each entry: the repository, the ruleset main when the entry holds a ruleset_id, the environment release with its branch policy and variable when the entry holds a release, and the Pages site, github-pages environment with its branch policy and collaborators when set."
  value       = local.imports

  # A failed precondition stops the plan: an entry with a release needs the ID of its live branch
  # policy, which the provider needs for the import.
  precondition {
    condition     = alltrue([for name, import_ids in local.imports : import_ids.release == null ? true : import_ids.release.policy != null])
    error_message = "An entry of ${var.repositories_file} holds a release and no release_policy_id. Read the ID with: devops gh api repos/<owner>/<repository>/environments/release/deployment-branch-policies"
  }

  precondition {
    condition     = alltrue([for name, import_ids in local.imports : import_ids.github_pages == null ? true : import_ids.github_pages.policy != null])
    error_message = "An entry of ${var.repositories_file} holds github_pages and no github_pages_policy_id. Read the ID with: devops gh api repos/<owner>/<repository>/environments/github-pages/deployment-branch-policies"
  }
}

output "devops_cli_quality_rules" {
  description = "Active quality rule types on devops-cli main read from the GitHub branch rules endpoint."
  value       = sort([for rule in jsondecode(data.github_rest_api.devops_cli_main_rules.body) : rule.type if contains(["code_quality", "code_coverage"], rule.type)])
}
