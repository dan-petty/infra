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

run "check_with_any_source_has_no_integration_id" {
  command = plan

  variables {
    settings = {
      name                       = "example"
      required_checks            = ["CI gate", "CodeQL"]
      required_checks_any_source = ["CodeQL"]
    }
  }

  # A check in required_checks_any_source has no integration_id, so any source can report it.
  assert {
    condition = alltrue([
      length(github_repository_ruleset.main.rules[0].required_status_checks[0].required_check) == 2,
      length([for check in github_repository_ruleset.main.rules[0].required_status_checks[0].required_check : check if check.context == "CodeQL" && check.integration_id == null]) == 1,
      length([for check in github_repository_ruleset.main.rules[0].required_status_checks[0].required_check : check if check.context == "CI gate" && check.integration_id == 15368]) == 1,
    ])
    error_message = "A check of required_checks_any_source must have no integration_id, and each other check must keep the ID of required_check_integration_id."
  }
}

run "any_source_check_outside_the_list_fails_the_validation" {
  command = plan

  variables {
    settings = {
      name                       = "example"
      required_checks            = ["CI gate"]
      required_checks_any_source = ["CodeQL"]
    }
  }

  expect_failures = [var.settings]
}

run "empty_ruleset_ref_include_fails_the_validation" {
  command = plan

  variables {
    settings = {
      name                = "example"
      ruleset_ref_include = []
    }
  }

  expect_failures = [var.settings]
}

run "ruleset_ref_include_sets_the_ref_conditions" {
  command = plan

  variables {
    settings = {
      name                = "example"
      ruleset_ref_include = ["refs/heads/main"]
    }
  }

  assert {
    condition     = toset(github_repository_ruleset.main.conditions[0].ref_name[0].include) == toset(["refs/heads/main"])
    error_message = "The ruleset must include the refs of settings.ruleset_ref_include."
  }
}

run "ruleset_merge_methods_default_to_the_repository" {
  command = plan

  variables {
    settings = {
      name               = "example"
      allow_merge_commit = true
    }
  }

  assert {
    condition     = toset(github_repository_ruleset.main.rules[0].pull_request[0].allowed_merge_methods) == toset(["squash", "merge"])
    error_message = "The ruleset must allow the merge methods of the repository when settings has no ruleset_allowed_merge_methods."
  }
}

run "ruleset_merge_methods_can_differ_from_the_repository" {
  command = plan

  variables {
    settings = {
      name                          = "example"
      ruleset_allowed_merge_methods = ["merge", "squash", "rebase"]
    }
  }

  assert {
    condition = alltrue([
      toset(github_repository_ruleset.main.rules[0].pull_request[0].allowed_merge_methods) == toset(["merge", "squash", "rebase"]),
      github_repository.this.allow_squash_merge,
      !github_repository.this.allow_merge_commit,
      !github_repository.this.allow_rebase_merge,
    ])
    error_message = "The ruleset must allow the methods of settings.ruleset_allowed_merge_methods and the repository must keep its own methods."
  }
}

run "unknown_ruleset_merge_method_fails_the_validation" {
  command = plan

  variables {
    settings = {
      name                          = "example"
      ruleset_allowed_merge_methods = ["fast-forward"]
    }
  }

  expect_failures = [var.settings]
}

run "empty_ruleset_merge_methods_fail_the_validation" {
  command = plan

  variables {
    settings = {
      name                          = "example"
      ruleset_allowed_merge_methods = []
    }
  }

  expect_failures = [var.settings]
}

run "ruleset_pull_request_and_status_check_switches" {
  command = plan

  variables {
    settings = {
      name                             = "example"
      ruleset_review_thread_resolution = true
      ruleset_do_not_enforce_on_create = false
    }
  }

  assert {
    condition = alltrue([
      github_repository_ruleset.main.rules[0].pull_request[0].required_review_thread_resolution,
      !github_repository_ruleset.main.rules[0].required_status_checks[0].do_not_enforce_on_create,
    ])
    error_message = "The switches ruleset_review_thread_resolution and ruleset_do_not_enforce_on_create must reach the ruleset."
  }
}

run "code_scanning_thresholds_are_settings" {
  command = plan

  variables {
    settings = {
      name                                    = "example"
      code_scanning_alerts_threshold          = "errors_and_warnings"
      code_scanning_security_alerts_threshold = "medium_or_higher"
    }
  }

  assert {
    condition = alltrue([
      length(github_repository_ruleset.main.rules[0].required_code_scanning) == 1,
      toset(flatten([for scanning in github_repository_ruleset.main.rules[0].required_code_scanning : [for tool in scanning.required_code_scanning_tool : tool.alerts_threshold]])) == toset(["errors_and_warnings"]),
      toset(flatten([for scanning in github_repository_ruleset.main.rules[0].required_code_scanning : [for tool in scanning.required_code_scanning_tool : tool.security_alerts_threshold]])) == toset(["medium_or_higher"]),
    ])
    error_message = "The CodeQL rule must take its two thresholds from settings."
  }
}

run "code_scanning_off_removes_the_rule" {
  command = plan

  variables {
    settings = {
      name          = "example"
      code_scanning = false
    }
  }

  assert {
    condition     = length(github_repository_ruleset.main.rules[0].required_code_scanning) == 0
    error_message = "The ruleset must hold no code scanning rule when settings.code_scanning is false."
  }
}

run "unknown_code_scanning_threshold_fails_the_validation" {
  command = plan

  variables {
    settings = {
      name                           = "example"
      code_scanning_alerts_threshold = "critical"
    }
  }

  expect_failures = [var.settings]
}

run "unknown_code_scanning_security_threshold_fails_the_validation" {
  command = plan

  variables {
    settings = {
      name                                    = "example"
      code_scanning_security_alerts_threshold = "errors"
    }
  }

  expect_failures = [var.settings]
}

run "homepage_url_reaches_the_repository" {
  command = plan

  variables {
    settings = {
      name         = "example"
      homepage_url = "https://example.com/"
    }
  }

  assert {
    condition     = github_repository.this.homepage_url == "https://example.com/"
    error_message = "The repository must take its homepage from settings.homepage_url."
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
