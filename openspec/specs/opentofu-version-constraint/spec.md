# opentofu-version-constraint Specification

## Purpose

Each module and example of `tf/` declares its minimum OpenTofu release where OpenTofu reads it, so an
older OpenTofu stops before it reads the configuration, and the checks of the OpenTofu job of CI pass
with the version files named `versions.tofu`.

## Requirements

### Requirement: OpenTofu refuses a release below the minimum
Each module of `tf/modules/` and each example of `tf/examples/` SHALL declare
`required_version = ">= 1.13.11"` in a file named `versions.tofu`, so that OpenTofu reads the
constraint and refuses an older release.

#### Scenario: An older OpenTofu stops on the module
- **WHEN** `tofu init -backend=false -input=false` runs in `tf/modules/example` with OpenTofu v1.13.10.
- **THEN** The command exits nonzero.

#### Scenario: The OpenTofu of the devtools image accepts the module
- **WHEN** `tofu init -backend=false -input=false` and then `tofu validate` run in
  `tf/modules/example` with an OpenTofu release of 1.13.11 or later.
- **THEN** Both commands exit 0.

### Requirement: No version constraint in a Terraform-suffix file
No file of `tf/` with the suffix `.tf` SHALL declare `required_version`, because OpenTofu ignores the
constraint of such a file: each of the 12 version declarations of `tf/` SHALL live in a
`versions.tofu` file, and no folder SHALL hold a `versions.tf` beside its `versions.tofu`.

#### Scenario: A search of the Terraform-suffix files finds no version constraint
- **WHEN** `find tf -name '*.tf' -exec grep -l 'required_version' {} +` runs from the repository root.
- **THEN** The command prints no path and exits nonzero.

#### Scenario: A search of the OpenTofu files finds the 12 version files
- **WHEN** `find tf -name '*.tofu' -exec grep -l 'required_version' {} + | wc -l` runs from the
  repository root.
- **THEN** The command prints `12`.

### Requirement: The tflint check of the OpenTofu job passes
`.tflint.hcl` SHALL turn off the rules `terraform_required_version` and
`terraform_required_providers`, because tflint 0.66.0 reads only `.tf` and `.tf.json` files and
reports both rules in each folder whose version declaration lives in a `.tofu` file.

#### Scenario: tflint reports no issue
- **WHEN** `tflint --recursive --config "$PWD/.tflint.hcl"` runs from the repository root.
- **THEN** The command exits 0 and prints no issue.
