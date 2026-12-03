# The offline test of the root. mock_provider "github" gives each computed attribute a value, so the
# runs plan the root with no GitHub token and no network. Run it with `tofu test` in this folder
# (tests/test-tf-github-root.sh does it).
mock_provider "github" {}

# Each run sets import_existing to false: OpenTofu 1.13.11 crashes on an import block under a mock
# provider. The import blocks get no offline run. The checks `tofu validate` and tflint read them, and
# the plan of the owner proves them against GitHub (README.md).
variables {
  import_existing = false
}

run "repositories_file_names_only_schema_keys" {
  command = plan

  assert {
    condition     = length(output.unknown_keys) == 0
    error_message = "The file repositories.yaml must name only keys of the schema."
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
  # with the ID `<repository>:<ruleset_id>` that the provider reads.
  assert {
    condition = jsonencode(output.imports) == jsonencode({
      "example-one" = { repository = "example-one", ruleset = "example-one:123456" }
      "example-two" = { repository = "example-two", ruleset = null }
    })
    error_message = "The output imports must hold the repository ID of each entry and the ruleset ID of an entry that names ruleset_id."
  }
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
