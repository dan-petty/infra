# Design

## Decisions

- **Put the rule in `renovate/base.json`, not in `.github/renovate.json`.**: Each repository that extends the preset runs OpenTofu, so each gets the fix. One rule replaces the local rule for `tf/github/**`.
- **Match by manager and dependency type, with no file condition.**: A new `versions.tf` is covered with no edit of the rule.
- **Set the bound to the OpenTofu release of the CI image, `>= 1.13.11`.**: CI tests this release, so the bound has evidence. An older release has no test.
- **Test the relation between the files.**: The test compares each bound with the pin of `tf/github/dan-petty`. It does not compare a setting to a literal.

## Rejected alternatives

- **A rule in `.github/renovate.json` with `matchFileNames` for `tf/modules/**` and `tf/examples/**`.**: Each new path needs a new rule, and other repositories keep the fault.
- **Keep `>= 1.17.2`.**: The number names no OpenTofu release.
- **`>= 1.6.0`, the oldest OpenTofu that has the used features.**: No test runs that release.
- **A test with `tofu init` that fails on a high bound.**: OpenTofu 1.13.11 accepts `>= 99.0.0` in `init`, `validate` and `plan`, so the check cannot fail.
