# Design

## Context

See `proposal.md` - Why and Feasibility. Each of the 12 folders of `tf/` holds one `versions.tf` with
a `terraform` block: `required_version = ">= 1.13.11"`, and in eight of them an additional
`required_providers` block.

## Decisions

- **Rename each `versions.tf` to `versions.tofu`, with the content unchanged.** OpenTofu 1.13.14
  enforces `required_version` from a `.tofu` file and ignores it in a `.tf` file, so the suffix is the
  whole fix. One file per folder keeps the `terraform` block whole.
- **Turn off `terraform_required_version` and `terraform_required_providers` in `.tflint.hcl`.** With
  the files renamed, `tflint --recursive --config "$PWD/.tflint.hcl"` (tflint 0.66.0, ruleset
  terraform 0.17.0) exits 2 with 12 findings of `terraform_required_version` and 8 findings of
  `terraform_required_providers`. tflint reads only `.tf` and `.tf.json` files, so the two rules can
  see nothing of a `.tofu` file. Each `rule` block holds a comment that names the reason, so it
  leaves with the tflint release that reads `.tofu` files.
- **Leave `renovate/` and `.github/renovate.json` alone.** Renovate 45.60.3 matches `**/*.tofu` in
  the `terraform` manager, so the provider pins of the renamed files keep their updates. The preset
  `renovate/base.json` of dan-petty/github-workflows turns the `required_version` dependency type of
  that manager off by manager name, which a `.tofu` file matches too.
- **Keep each `.terraform.lock.hcl`.** The lock file of each example and of
  `tf/modules/github-repository` names each provider and its checksums, not a file of the folder, so
  it needs no change.
- **Add no test script to `tests/`.** The fault is a version constraint that OpenTofu does not read.
  The commands of the tasks show it with two OpenTofu releases offline, and the `OpenTofu` job of CI
  validates `tf/examples/aws` after the merge. A script in `tests/` would need an OpenTofu older than
  the release of the devtools image, which the image does not hold, and a case that reads the text of
  the files would test the declaration and not the behavior.

## Rejected alternatives

- **Add a `versions.tofu` beside each `versions.tf` with the same `required_version`.** The
  `required_version` would stay in the `.tf` files, which the issue refuses. It also breaks the
  folder: a `.tofu` file replaces the `.tf` file of the same base name, and OpenTofu 1.13.14 listed no
  provider of the `required_providers` block of a `versions.tf` that had a `versions.tofu` beside it,
  so the examples would lose their provider pins.
- **Move only `required_version` to `versions.tofu` and the `required_providers` block to a `.tf`
  file with another base name, such as `providers.tf`.** OpenTofu 1.13.14 reads both files and tflint
  keeps the two rules. Rejected because it splits one `terraform` block over two files and a new name
  in 12 folders, for a check that tflint will regain when it reads `.tofu` files.
- **Keep `versions.tf` and add a `versions.tofu` that holds a copy of its `terraform` block.** The
  copy in the `.tf` file enforces nothing, and the `.tofu` file would replace the `.tf` file.
- **Pass `--disable-rule` to tflint from the job of `.github/workflows/ci.yml`.** The job `tofu`
  calls the reusable workflow `opentofu.yml` of dan-petty/github-workflows, which runs
  `tflint --recursive --config "$PWD/.tflint.hcl"` with no input for extra flags. The setting stays
  in `.tflint.hcl`, which this repository owns.

## Risks / Trade-offs

- [tflint stops checking that a folder declares `required_version` and a version constraint of each
  provider it uses] → the rule blocks in `.tflint.hcl` name the reason and leave with a tflint release
  that reads `.tofu` files; OpenTofu itself refuses a version below the bound, and it requires a
  source for a provider outside the `hashicorp` namespace.
- [A consumer on an OpenTofu older than 1.13.11 fails where it worked before] → the declared minimum
  is unchanged, and the bound names the release of the devtools image, which CI tests.

## Open Questions

- Which release of tflint reads `.tofu` files? None up to 0.66.0 (2026-11-08), and the request
  terraform-linters/tflint#2609 is closed as not planned. Nothing in this change needs it.
