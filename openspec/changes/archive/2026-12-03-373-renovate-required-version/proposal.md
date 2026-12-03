# Proposal: stop Renovate from raising required_version

## Why
The `required_version` of each `versions.tf` in `tf/modules` and `tf/examples` read `>= 1.17.2` or `>= 1.17.3`. The Renovate `terraform` manager raised these numbers with the releases of hashicorp/terraform (#103, #347). The repository runs OpenTofu 1.13.11, so the numbers name no OpenTofu release. `tofu validate`, `tofu init` and `tofu plan` of OpenTofu 1.13.11 accept even `>= 99.0.0`, so no check showed the error.

## What Changes
- `renovate/base.json`: a package rule turns off the `terraform` manager for the dependency type `required_version`, in each repository that extends the preset. It replaces the rule of `.github/renovate.json` that covered only `tf/github/**`.
- `.github/renovate.json`: the rule for `tf/github/**` leaves, because the preset covers it.
- The ten `versions.tf` files of `tf/modules` and `tf/examples` get the lower bound `>= 1.13.11`, the OpenTofu release of the devtools image.
- `tests/test-renovate-presets.sh`: two cases. One checks the rule of the preset. One checks that each lower bound is at or below the OpenTofu pin of `tf/github/dan-petty`.

## Capabilities
### New Capabilities
- `renovate-opentofu-version`: Renovate leaves `required_version` to the person who moves the OpenTofu version, and each bound names an OpenTofu release.

## Impact
- The next Renovate run opens no `required_version` update. A person reads the dependency dashboard to confirm.
- A consumer of the preset that runs Terraform loses the `required_version` update too. The presets are for OpenTofu repositories.

## Existing Tool Considered
Renovate (in use): one package rule in the shared preset, no code. The alternatives check of #373 lists no tool that picks the OpenTofu bound, so the bound is a manual edit.
