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
  description = "The IDs of the import blocks for each entry: the repository, and the ruleset main when the entry holds a ruleset_id."
  value       = local.imports
}
