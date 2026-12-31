# Tasks

## 1. Rename the version files

Kind: manifests. Reads: `tf/examples/*/versions.tf`, `tf/modules/*/versions.tf`. Changes: the twelve
`versions.tofu` files.

- [x] 1.1 Rename the six `versions.tf` files of `tf/examples/` to `versions.tofu` with the content of
  each file unchanged
  - Verification: `$ find tf/examples -name 'versions.tofu' | wc -l` prints `6` and
    `$ find tf/examples -name 'versions.tf' | wc -l` prints `0`
- [x] 1.2 Rename the six `versions.tf` files of `tf/modules/` to `versions.tofu` with the content of
  each file unchanged
  - Verification: `$ find tf/modules -name 'versions.tofu' | wc -l` prints `6` and
    `$ find tf/modules -name 'versions.tf' | wc -l` prints `0`
- [x] 1.3 Run the searches of the acceptance criteria of the issue from the repository root
  - Verification: `$ find tf -name '*.tf' -exec grep -l 'required_version' {} +` prints no path and
    exits 1, and `$ find tf -name '*.tofu' -exec grep -l 'required_version' {} + | wc -l` prints `12`

## 2. Keep the checks of the OpenTofu job green

Kind: manifests. Reads: `.tflint.hcl`, `tf/`. Changes: `.tflint.hcl`.

- [x] 2.1 Turn off `terraform_required_version` and `terraform_required_providers` in `.tflint.hcl`,
  with a comment that names tflint 0.66.0 and the `.tofu` files that tflint skips
  - Verification: `$ tflint --recursive --config "$PWD/.tflint.hcl"` exits 0 and prints no issue
- [x] 2.2 Check the format of the renamed files and the validation of the two folders that need no
  provider
  - Verification: `$ tofu fmt -check -recursive tf/` exits 0 and
    `$ tofu -chdir=tf/modules/example init -backend=false -input=false && tofu -chdir=tf/modules/example validate`
    exits 0 and
    `$ tofu -chdir=tf/examples/example init -backend=false -input=false && tofu -chdir=tf/examples/example validate`
    exits 0
- [x] 2.3 Remove the `.terraform` directories that the runs of step 2.2 wrote under `tf/`
  - Verification: `$ find tf -name '.terraform' | wc -l` prints `0`

## 3. Show that OpenTofu enforces the minimum version

Kind: other (verification). Reads: `tf/modules/example/versions.tofu`. Changes: none.

- [x] 3.1 Download OpenTofu v1.13.10 into a directory outside the checkout and confirm that it refuses
  `tf/modules/example`, while the `tofu` on `PATH` accepts it
  - Verification:
    `$ mkdir -p /tmp/tofu-1.13.10 && curl -sSL https://github.com/opentofu/opentofu/releases/download/v1.13.10/tofu_1.13.10_linux_amd64.tar.gz | tar xz -C /tmp/tofu-1.13.10 tofu`
    gives `/tmp/tofu-1.13.10/tofu`,
    `$ /tmp/tofu-1.13.10/tofu -chdir=tf/modules/example init -backend=false -input=false` exits
    nonzero, `$ tofu -chdir=tf/modules/example init -backend=false -input=false` exits 0, and
    `$ rm -rf tf/modules/example/.terraform` leaves `$ find tf -name '.terraform' | wc -l` at `0`

## 4. Documents

Kind: documents. Reads: `tf/examples/README.md`. Changes: `tf/examples/README.md`.

- [x] 4.1 Name `versions.tofu` in `tf/examples/README.md`, where the file named `versions.tf` pins a
  provider
  - Verification: `$ grep -n 'versions.tofu' tf/examples/README.md` prints the line and
    `$ grep -n 'versions.tf' tf/examples/README.md` prints nothing

## 5. Archive the change

Kind: other. Changes: `openspec/changes/`.

- [x] 5.1 Archive the change in the last commit of the pull request
  - Verification: `$ ls openspec/changes/archive | grep -- -716-enforce-opentofu-minimum-version-in-tofu`

## Workflow follow-up

- Pending an agent: after the merge, read the conclusion of the job `OpenTofu` of the CI run of the
  merge commit on `main` with `gh run list --workflow ci.yml --branch main --limit 1 --json databaseId,conclusion`
  and `gh run view <databaseId> --json jobs`, and post one comment that names the conclusion of the
  job `OpenTofu`, whose `tofu validate` of `tf/examples/aws` proves the acceptance criterion of the
  issue with the OpenTofu of the devtools image.
