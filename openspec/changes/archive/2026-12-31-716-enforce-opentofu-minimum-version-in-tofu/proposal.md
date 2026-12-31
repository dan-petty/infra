# Proposal: enforce the OpenTofu minimum version in .tofu files

## Why

The 12 version files of `tf/` declare `required_version = ">= 1.13.11"` in a `versions.tf`, and
OpenTofu ignores that declaration: a folder with `required_version = ">= 1.13.99"` in `versions.tf`
runs `tofu init -backend=false` and `tofu validate` with OpenTofu 1.13.14 and exits 0 (#716). OpenTofu
reads the constraint only from a file with the `.tofu` suffix, so no folder of `tf/` enforces its
minimum release today.

## What Changes

- The 12 `versions.tf` files of `tf/examples/` and `tf/modules/` become `versions.tofu`, with their
  content unchanged: `required_version = ">= 1.13.11"` and each `required_providers` block. No
  `versions.tf` stays.
- `.tflint.hcl` turns off the rules `terraform_required_version` and
  `terraform_required_providers`, because tflint 0.66.0 reads only `.tf` and `.tf.json` files and
  reports both rules in the folders whose version file is a `.tofu` file.
- `tf/examples/README.md` names `versions.tofu` where it names `versions.tf`.
- No module input, provider pin or lock file changes. An OpenTofu older than 1.13.11 now stops on
  `tofu init` in each module and example; the declared minimum is the same as before.
- The change fits one pull request.

## Capabilities

### New Capabilities

- `opentofu-version-constraint`: the minimum OpenTofu release of each module and example of `tf/` is
  enforced by OpenTofu, and the checks of the OpenTofu job of CI pass with the version files named
  `versions.tofu`.

### Modified Capabilities

None.

## Impact

- Each module of `tf/modules/` and each example of `tf/examples/` makes OpenTofu read its
  `required_version` and its `required_providers`, so an OpenTofu below 1.13.11 stops there.
- tflint no longer checks that a folder declares `required_version` or a version constraint of each
  provider it uses: tflint 0.66.0 skips a `.tofu` file, and terraform-linters/tflint#2609 (closed as
  not planned) asked for the support.
- Renovate keeps the provider updates of the renamed files: the `terraform` manager of Renovate
  45.60.3 matches `**/*.tofu`. Its shared preset turns off the `required_version` dependency type of
  that manager by manager name, as the archived change `2026-12-03-373-renovate-required-version`
  records, so the bound stays a manual edit.
- `trivy config` reads a `.tofu` file as it reads a `.tf` file, so the scan of each example keeps its
  findings.

## Feasibility

**Premise verdict:** holds

Confirmed on 2026-12-31 with the `tofu` on `PATH` and with the release of OpenTofu v1.13.10 from
github.com/opentofu/opentofu:

- A scratch folder with `terraform { required_version = ">= 1.13.99" }` in `versions.tf` runs
  `tofu init -backend=false` and `tofu validate` with OpenTofu v1.13.14 and exits 0. The same file
  named `versions.tofu` makes `tofu init -backend=false` exit 1 with the error `Incompatible module`.
- The same pair with OpenTofu v1.13.10 downloaded from the release `v1.13.10`: `versions.tf` exits 0
  and `versions.tofu` exits 1. The design note of the archived change
  `2026-12-03-373-renovate-required-version` records the same for OpenTofu 1.13.11.
- A `versions.tofu` next to a `versions.tf` of the same base name replaces that file: OpenTofu 1.13.14
  listed in `tofu providers` no provider of the `required_providers` block of the `versions.tf`. Two
  files with different base names merge, so both are read.
- A scratch copy of `tf/` with the 12 files renamed: `tofu fmt -check -recursive tf/` exits 0;
  `tflint --recursive --config .tflint.hcl` with tflint 0.66.0 exits 2 with
  `terraform_required_version` and `terraform_required_providers`, and exits 0 with the two rule
  blocks of `.tflint.hcl`; `tofu -chdir=tf/modules/example init -backend=false` and `tofu validate`
  exit 0, and so does the pair for `tf/examples/example`.
- `trivy config` reports a finding of a `.tofu` file as it reports the same finding of a `.tf` file.
- Renovate 45.60.3, `dist/modules/manager/terraform/index.js`:
  `managerFilePatterns: ["**/*.tf", "**/*.tofu"]`.

The criterion of the issue that runs `tofu validate` in `tf/examples/aws` with OpenTofu 1.13.10 and
1.13.13 cannot run in the checkout: `tofu init` there fetches the AWS provider from the registry,
which the environment refuses. The tasks run the same check in `tf/modules/example`, which needs no
provider, and the post-merge read reads the `OpenTofu` job of CI, which validates `tf/examples/aws`.

## Existing Tool Considered

The `.tofu` file suffix of OpenTofu itself, in use: OpenTofu reads `required_version` from such a
file, so the change adds no tool, no library and no code. The alternatives check of #716 records no
tool for this need. The change deletes no internal code: it renames 12 files and turns off two rules
of the tflint check in `.tflint.hcl`.
