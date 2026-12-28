# Proposal: #693

## Why

The role `gvisor` cannot set the platform of `runsc` (#693), so each node uses `systrap`. gVisor recommends
`kvm` on a physical server. In a trial of agent pods (dan-petty/devops-cli#11325), implementation jobs took
91% more time under `runsc` with `systrap` than under `runc`, and the limit is 25%.

## What Changes

- The variable `gvisor_platform`: `systrap` (default) or `kvm`.
- The role writes the value to `runsc.toml`.
- With `kvm`, the role stops before its first change when the host has no KVM device.

## Capabilities

Modifies `ansible-gvisor-role`.

## Impact

With the default, the next run of the role adds one key to `runsc.toml` with the value that `runsc` has
without it. It restarts nothing. The change fits one pull request.

## Existing Tool Considered

`runsc` has the flag `platform`, and the Ansible module `template` writes the file. No tool is built.
