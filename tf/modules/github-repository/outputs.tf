output "name" {
  description = "The name of the repository."
  value       = github_repository.this.name
}

output "full_name" {
  description = "The name of the repository with its owner."
  value       = github_repository.this.full_name
}

output "html_url" {
  description = "The URL of the repository on GitHub."
  value       = github_repository.this.html_url
}

output "main_ruleset_id" {
  description = "The ID of the ruleset main."
  value       = github_repository_ruleset.main.ruleset_id
}
