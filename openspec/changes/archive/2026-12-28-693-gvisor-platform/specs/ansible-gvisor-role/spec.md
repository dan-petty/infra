## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: The defaults keep nvproxy off

The role SHALL write `nvproxy = "false"` and `nvproxy-allowed-driver-capabilities = "compute,utility"` to the table `[runsc_config]` of `runsc.toml` when a play sets neither `gvisor_nvproxy_enabled` nor `gvisor_nvproxy_allowed_driver_capabilities`.

#### Scenario: No play sets a value

- **WHEN** `ansible/tests/gvisor_defaults.yml` renders `templates/runsc.toml.j2` with the defaults of the role
- **THEN** the table `[runsc_config]` has `systemd-cgroup = "true"`, `platform = "systrap"`, `nvproxy = "false"` and `nvproxy-allowed-driver-capabilities = "compute,utility"`, and no other key
