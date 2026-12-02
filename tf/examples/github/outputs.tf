output "full_name" {
  description = "The name of the repository with its owner."
  value       = module.github_repository.full_name
}

output "html_url" {
  description = "The URL of the repository on GitHub."
  value       = module.github_repository.html_url
}

output "main_ruleset_id" {
  description = "The ID of the ruleset main."
  value       = module.github_repository.main_ruleset_id
}
