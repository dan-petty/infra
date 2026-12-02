# The offline test of the root. mock_provider "github" gives each computed attribute a value, so the
# runs plan the root with no GitHub token and no network. Run it with `tofu test` in this folder
# (tests/test-tf-github-root.sh does it).
mock_provider "github" {}

run "no_entry" {
  command = plan

  assert {
    condition     = length(output.repositories) == 0
    error_message = "The file repositories.yaml must hold no entry yet."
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
