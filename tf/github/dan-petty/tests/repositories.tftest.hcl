# The offline test of the root. mock_provider "github" gives each computed attribute a value, so the
# runs plan the root with no GitHub token and no network. Run it with `tofu test` in this folder
# (tests/test-tf-github-root.sh does it).
mock_provider "github" {
  mock_data "github_rest_api" {
    defaults = {
      body = "[{\"type\":\"code_quality\",\"ruleset_id\":28634383},{\"type\":\"code_coverage\",\"ruleset_id\":28634383}]"
    }
  }
}

# Each run sets import_existing to false: OpenTofu 1.13.11 crashes on an import block under a mock
# provider. The import blocks get no offline run. The checks `tofu validate` and tflint read them, and
# the plan of `devops tf converge` proves them against GitHub (README.md).
variables {
  import_existing = false
}

run "repositories_file_names_only_schema_keys" {
  command = plan

  assert {
    condition     = length(output.unknown_keys) == 0
    error_message = "The file repositories.yaml must name only keys of the schema."
  }

  assert {
    condition = jsonencode({
      pages         = output.imports["devops-cli"].pages
      github_pages  = output.imports["devops-cli"].github_pages
      collaborators = output.imports["devops-cli"].collaborators
      }) == jsonencode({
      pages = "devops-cli"
      github_pages = {
        environment = "devops-cli:github-pages"
        policy      = "devops-cli:github-pages:59384566"
      }
      collaborators = "devops-cli"
    })
    error_message = "The devops-cli entry must declare Pages, github-pages with policy 59384566 and collaborators."
  }
}

run "entries_with_known_keys" {
  command = plan

  variables {
    repositories_file = "tests/fixtures/valid.yaml"
  }

  assert {
    condition     = toset(keys(output.repositories)) == toset(["example-one", "example-two"])
    error_message = "The root must plan one repository for each key of the file."
  }
}

run "imports_follow_the_entries" {
  command = plan

  variables {
    repositories_file = "tests/fixtures/valid.yaml"
  }

  # Each entry imports its repository. An entry with a ruleset_id also imports its ruleset main,
  # with the ID `<repository>:<ruleset_id>` that the provider reads. These entries have no release.
  assert {
    condition = jsonencode(output.imports) == jsonencode({
      "example-one" = {
        repository    = "example-one"
        ruleset       = "example-one:123456"
        release       = null
        pages         = null
        github_pages  = null
        collaborators = null
      }
      "example-two" = {
        repository    = "example-two"
        ruleset       = null
        release       = null
        pages         = null
        github_pages  = null
        collaborators = null
      }
    })
    error_message = "The output imports must hold the repository ID of each entry and the ruleset ID of an entry that names ruleset_id."
  }
}

run "release_imports_follow_the_entries" {
  command = plan

  variables {
    repositories_file = "tests/fixtures/release.yaml"
  }

  # An entry with a release also imports its environment `<repository>:release`, its branch policy
  # `<repository>:release:<release_policy_id>` and its variable
  # `<repository>:release:RELEASE_APP_CLIENT_ID`. An entry with no release imports none of them.
  assert {
    condition = jsonencode(output.imports) == jsonencode({
      "example-plain" = {
        repository = "example-plain", ruleset = "example-plain:123457"
        release    = null, pages = null, github_pages = null, collaborators = null
      }
      "example-release" = {
        repository = "example-release", ruleset = "example-release:123456"
        release = {
          environment = "example-release:release"
          policy      = "example-release:release:654321"
          variable    = "example-release:release:RELEASE_APP_CLIENT_ID"
        }
        pages = null, github_pages = null, collaborators = null
      }
    })
    error_message = "The output imports must hold the environment, the branch policy and the variable of an entry that has a release, and no release for an entry without one."
  }
}

run "release_without_a_policy_id_fails_the_plan" {
  command = plan

  variables {
    repositories_file = "tests/fixtures/release-without-policy.yaml"
  }

  expect_failures = [output.imports]
}

run "live_ruleset_fields_are_schema_keys" {
  command = plan

  variables {
    repositories_file = "tests/fixtures/live-ruleset.yaml"
  }

  assert {
    condition     = length(output.unknown_keys) == 0
    error_message = "The schema must name each field that lets the module write a live ruleset."
  }
}

run "unknown_key_fails_the_plan" {
  command = plan

  variables {
    repositories_file = "tests/fixtures/unknown-key.yaml"
  }

  expect_failures = [output.repositories]

  assert {
    condition     = jsonencode(output.unknown_keys) == jsonencode({ "example-one" = ["vizibility"] })
    error_message = "The output unknown_keys must name the key vizibility of the entry example-one."
  }
}

run "pages_and_collaborators_imports_follow_the_entries" {
  command = plan

  variables {
    repositories_file = "tests/fixtures/pages-collaborators.yaml"
  }

  assert {
    condition     = length(output.unknown_keys) == 0
    error_message = "The schema must name pages, github_pages, github_pages_policy_id and collaborators."
  }

  assert {
    condition = jsonencode(output.imports) == jsonencode({
      "example-pages" = {
        repository = "example-pages"
        ruleset    = "example-pages:123456"
        release    = null
        pages      = "example-pages"
        github_pages = {
          environment = "example-pages:github-pages"
          policy      = "example-pages:github-pages:765432"
        }
        collaborators = "example-pages"
      }
      "example-plain" = {
        repository    = "example-plain"
        ruleset       = "example-plain:123457"
        release       = null
        pages         = null
        github_pages  = null
        collaborators = null
      }
    })
    error_message = "The output imports must hold the Pages, github-pages and collaborator IDs of an entry that sets them, and null for an entry without them."
  }
}

run "github_pages_without_a_policy_id_fails_the_plan" {
  command = plan

  variables {
    repositories_file = "tests/fixtures/github-pages-without-policy.yaml"
  }

  expect_failures = [output.imports]
}

run "missing_code_coverage_rule_fails_the_plan" {
  command = plan

  override_data {
    target = data.github_rest_api.devops_cli_main_rules
    values = {
      body = "[{\"type\":\"code_quality\",\"ruleset_id\":28634383}]"
    }
  }

  expect_failures = [data.github_rest_api.devops_cli_main_rules]
}
