# Proposal: #658

## Why

infra holds a second copy of the private-data guard (#658): `.gitleaks.toml`,
`scripts/private-data-scan.sh` and `tests/test-private-data-scan.sh`, 261 lines. Both guard jobs of infra
pass the copy as `gitleaks-config`, so the shared rules of dan-petty/github-workflows never run here. #544
selected the copy, because the shared rules refused the AKS pod CIDR `10.244.0.0/16`. They admit it since
`v0.19.0`, and they have six more exceptions that the copy lacks, such as the Bash paths below `/dev/tcp/`.

The hook file of infra also has 2 of the 18 hooks that the repository template gives a new repository.

## What Changes

- The three files of the copy go. The job `private-data` of `ci.yml` drops the input `gitleaks-config`, so
  it runs the shared rules. The second call of the guard, `private-data.yml`, goes: the template answer
  `private_data_workflow` is `false`.
- `.pre-commit-config.yaml` takes the hook `private-data-guard` of github-workflows and the file checks
  of the template, two of them with a flag that lets them work in CI. It takes no hook of commitizen.
- The template goes from `v0.22.16` to `v0.25.0`.

## Capabilities

Modifies `azure-aks` and `renovate-titles`, whose scenarios name the script.

## Impact

No template of infra changes, so no consumer sees a difference. The change fits one pull request.

## Feasibility

The shared rules give no finding on the tree of `45ffe33`. The shared hook refuses a private address, a
name of a local network and a device path, and it admits `10.244.0.0/16` and the RFC 5737 addresses.
The test of the shared guard passes at `v0.25.0`. All hooks pass on all files.

## Existing Tool Considered

The guard of dan-petty/github-workflows, which six other repositories call. The change builds nothing and
deletes 261 lines of code.
