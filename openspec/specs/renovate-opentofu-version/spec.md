# renovate-opentofu-version Specification

## Purpose

The `required_version` of the OpenTofu files names an OpenTofu release, so the shared Renovate preset does not raise it with the versions of hashicorp/terraform.

## Requirements

### Requirement: Renovate leaves required_version to the OpenTofu version
The shared Renovate preset `renovate/base.json` SHALL turn off the `terraform` manager for the dependency type `required_version`, in each file. Each lower bound of `required_version` in `tf/modules` and `tf/examples` SHALL be at or below the OpenTofu pin of `tf/github/dan-petty`.

#### Scenario: The preset and the bounds agree with OpenTofu
- **WHEN** `tests/test-renovate-presets.sh` runs
- **THEN** the case of `required_version` passes: the preset has the rule, and no `versions.tf` has a bound above the pin
