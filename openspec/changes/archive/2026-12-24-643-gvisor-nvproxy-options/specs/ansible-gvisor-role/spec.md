## ADDED Requirements

### Requirement: The defaults keep nvproxy off

The role SHALL write `nvproxy = "false"` and `nvproxy-allowed-driver-capabilities = "compute,utility"` to the table `[runsc_config]` of `runsc.toml` when a play sets neither `gvisor_nvproxy_enabled` nor `gvisor_nvproxy_allowed_driver_capabilities`.

#### Scenario: No play sets a value

- **WHEN** `ansible/tests/gvisor_defaults.yml` renders `templates/runsc.toml.j2` with the defaults of the role
- **THEN** the table `[runsc_config]` has `systemd-cgroup = "true"`, `nvproxy = "false"` and `nvproxy-allowed-driver-capabilities = "compute,utility"`, and no other key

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
