# The offline test of the module. mock_provider "github" gives each computed attribute a value, so
# the runs plan the module with no GitHub token and no network. Run it with
# `tofu test` in this folder.
mock_provider "github" {}

variables {
  settings = {
    name = "example"
  }
}

run "settings_with_only_a_name" {
  command = plan

  assert {
    condition     = github_repository.this.name == "example"
    error_message = "The repository must take its name from settings.name."
  }

  assert {
    condition     = github_repository_vulnerability_alerts.this.enabled && github_repository_vulnerability_alerts.this.repository == "example"
    error_message = "The module must enable the vulnerability alerts of the repository."
  }

  assert {
    condition     = github_workflow_repository_permissions.this.repository == "example"
    error_message = "The module must set the workflow permissions of the repository."
  }

  assert {
    condition     = length(github_repository_environment.release) == 0
    error_message = "The module must not create the environment release when settings has no release."
  }
}

run "main_ruleset_holds_the_rules" {
  command = plan

  assert {
    condition = alltrue([
      github_repository_ruleset.main.name == "main",
      github_repository_ruleset.main.rules[0].deletion,
      github_repository_ruleset.main.rules[0].non_fast_forward,
      length(github_repository_ruleset.main.rules[0].pull_request) == 1,
      length(github_repository_ruleset.main.rules[0].required_code_scanning) == 1,
      length(github_repository_ruleset.main.rules[0].required_status_checks) == 1,
    ])
    error_message = "The main ruleset must hold the deletion, non fast-forward, pull request, code scanning and status check rules."
  }
}

run "empty_check_list_has_no_status_check_rule" {
  command = plan

  variables {
    settings = {
      name            = "example"
      required_checks = []
    }
  }

  assert {
    condition     = length(github_repository_ruleset.main.rules[0].required_status_checks) == 0
    error_message = "The main ruleset must hold no required status checks rule for an empty check list."
  }
}

run "each_check_becomes_a_required_check" {
  command = plan

  variables {
    settings = {
      name            = "example"
      required_checks = ["CI gate", "PR title / Semantic PR title"]
    }
  }

  assert {
    condition     = length(github_repository_ruleset.main.rules[0].required_status_checks[0].required_check) == 2
    error_message = "The rule must hold one required check for each entry of the list."
  }
}

run "release_creates_the_environment" {
  command = plan

  variables {
    settings = {
      name    = "example"
      release = { client_id = "Iv1.0123456789abcdef" }
    }
  }

  assert {
    condition     = length(github_repository_environment.release) == 1
    error_message = "The module must create the environment release when settings has release."
  }

  assert {
    condition     = github_repository_environment_deployment_policy.release_main[0].branch_pattern == "main" && github_repository_environment_deployment_policy.release_main[0].environment == "release"
    error_message = "Only the branch main must deploy to the environment release."
  }

  assert {
    condition     = github_actions_environment_variable.release_app_client_id[0].variable_name == "RELEASE_APP_CLIENT_ID" && github_actions_environment_variable.release_app_client_id[0].value == "Iv1.0123456789abcdef"
    error_message = "The environment release must hold the variable RELEASE_APP_CLIENT_ID."
  }
}

run "internal_visibility_fails_the_validation" {
  command = plan

  variables {
    settings = {
      name       = "example"
      visibility = "internal"
    }
  }

  expect_failures = [var.settings]
}

run "other_validations_fail" {
  command = plan

  variables {
    settings = {
      name                         = "example"
      default_workflow_permissions = "admin"
    }
  }

  expect_failures = [var.settings]
}

run "squash_merge_commit_title_fails_the_validation" {
  command = plan

  variables {
    settings = {
      name                      = "example"
      squash_merge_commit_title = "MERGE_MESSAGE"
    }
  }

  expect_failures = [var.settings]
}

run "squash_merge_commit_message_fails_the_validation" {
  command = plan

  variables {
    settings = {
      name                        = "example"
      squash_merge_commit_message = "SUMMARY"
    }
  }

  expect_failures = [var.settings]
}

run "no_merge_method_fails_the_validation" {
  command = plan

  variables {
    settings = {
      name               = "example"
      allow_squash_merge = false
    }
  }

  expect_failures = [var.settings]
}

run "repeated_required_check_fails_the_validation" {
  command = plan

  variables {
    settings = {
      name            = "example"
      required_checks = ["CI gate", "CI gate"]
    }
  }

  expect_failures = [var.settings]
}
