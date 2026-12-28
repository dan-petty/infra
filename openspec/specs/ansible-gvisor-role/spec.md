# ansible-gvisor-role Specification

## Purpose

Define how the role `dan_petty.infra.gvisor` configures the runtime `runsc` in containerd, and when the role accepts the runtime entry that containerd lists.

## Requirements

### Requirement: The runtime runsc gets the mount annotations of a pod

The containerd template of the role SHALL give the pod annotations `dev.gvisor.spec.mount.*` to the runtime `runsc`, and SHALL give no annotation `dev.gvisor.flag.*`.

#### Scenario: The template and the check name the same annotations

- **WHEN** `tests/test-ansible-collection.sh` runs `ansible/tests/gvisor_defaults.yml`
- **THEN** the play finds the list `gvisor_pod_annotations` of the role as the value of `pod_annotations` in the containerd template, and exits 0

### Requirement: The role accepts only the runtime entry that it sets

The role SHALL restart the node service, or stop with an error after the restart, when the entry of `runsc` in the output of `crictl info` has another runtime type, `ConfigPath` or `PodAnnotations` than the role sets.

#### Scenario: containerd still has the config of before

- **WHEN** the entry of `runsc` has the runtime type and the `ConfigPath` of the role, and `PodAnnotations` is `null`
- **THEN** the role does not accept the entry

#### Scenario: The entry passes the flags of runsc

- **WHEN** `PodAnnotations` of the entry is `["dev.gvisor.*"]`
- **THEN** the role does not accept the entry

#### Scenario: containerd has the config of the role

- **WHEN** the runtime type, the `ConfigPath` and `PodAnnotations` of the entry are the values of the role
- **THEN** the role accepts the entry

### Requirement: The defaults keep nvproxy off

The role SHALL write `nvproxy = "false"` and `nvproxy-allowed-driver-capabilities = "compute,utility"` to the table `[runsc_config]` of `runsc.toml` when a play sets neither `gvisor_nvproxy_enabled` nor `gvisor_nvproxy_allowed_driver_capabilities`.

#### Scenario: No play sets a value

- **WHEN** `ansible/tests/gvisor_defaults.yml` renders `templates/runsc.toml.j2` with the defaults of the role
- **THEN** the table `[runsc_config]` has `systemd-cgroup = "true"`, `platform = "systrap"`, `nvproxy = "false"` and `nvproxy-allowed-driver-capabilities = "compute,utility"`, and no other key

### Requirement: The role writes the nvproxy options of a play

The role SHALL write the value of `gvisor_nvproxy_enabled` as `nvproxy`, and the names of `gvisor_nvproxy_allowed_driver_capabilities` as one string with commas, to the table `[runsc_config]` of `runsc.toml`.

#### Scenario: An inventory turns nvproxy on

- **WHEN** `gvisor_nvproxy_enabled` is `true` and `gvisor_nvproxy_allowed_driver_capabilities` is `[compute, utility, graphics]`
- **THEN** the table `[runsc_config]` has `nvproxy = "true"` and `nvproxy-allowed-driver-capabilities = "compute,utility,graphics"`

#### Scenario: The command line gives strings

- **WHEN** `gvisor_nvproxy_enabled` is the string `yes` and `gvisor_nvproxy_allowed_driver_capabilities` is the string `compute,utility,graphics`
- **THEN** the table `[runsc_config]` has the same two values as for the inventory

### Requirement: The role refuses bad nvproxy values

The argument check of the role SHALL stop the role before its first task when `gvisor_nvproxy_enabled` is not a boolean, or when `gvisor_nvproxy_allowed_driver_capabilities` has a name that `runsc` does not accept.

#### Scenario: A play sets two bad values

- **WHEN** `gvisor_nvproxy_enabled` is `not-a-bool` and `gvisor_nvproxy_allowed_driver_capabilities` has the name `no-such-capability`
- **THEN** the argument check stops the role, and its message names both variables

### Requirement: The role writes the platform of runsc

The role SHALL write the value of `gvisor_platform` as `platform` to the table `[runsc_config]` of `runsc.toml`. The default SHALL be `systrap`.

#### Scenario: No play sets the platform

- **WHEN** `ansible/tests/gvisor_defaults.yml` renders `templates/runsc.toml.j2` with the defaults of the role
- **THEN** the table `[runsc_config]` has `platform = "systrap"`

#### Scenario: An inventory selects kvm

- **WHEN** `gvisor_platform` is `kvm`
- **THEN** the table `[runsc_config]` has `platform = "kvm"`

### Requirement: The role refuses a platform that cannot start a sandbox

The role SHALL stop before it changes the host when `gvisor_platform` is not `systrap` or `kvm`, or when it is `kvm` and the host has no KVM device.

#### Scenario: The platform is unknown

- **WHEN** `gvisor_platform` is `ptrace`
- **THEN** the argument check stops the role, and its message names the variable

#### Scenario: The host has no KVM device

- **WHEN** `gvisor_platform` is `kvm` and the KVM device does not exist
- **THEN** the role stops, and its message names the device
