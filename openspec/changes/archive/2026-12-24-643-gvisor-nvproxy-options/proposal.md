# Proposal: #643

## Why

The role `gvisor` writes only `systemd-cgroup` to `runsc.toml` (#643). A pod of the RuntimeClass cannot
use the NVIDIA GPU of its node, and OpenGL also needs the driver capability `graphics`, which `runsc`
does not allow by default.

## What Changes

- Two variables: `gvisor_nvproxy_enabled` (default `false`) and
  `gvisor_nvproxy_allowed_driver_capabilities` (default `[compute, utility]`).
- The role writes `runsc.toml` from a template that gives both values to `runsc`.
- The argument check refuses a capability name that `runsc` does not know.

## Capabilities

Modifies `ansible-gvisor-role`.

## Impact

With the defaults, the next run of the role adds two keys to `runsc.toml` with the values that `runsc`
has without them. It restarts nothing. The change fits one pull request.

## Feasibility

The source of gVisor `release-20261109.0`, the default pin, shows that the shim gives each key of
`[runsc_config]` to `runsc` as a flag and reads only string values (`pkg/shim/v1/runsc/options.go`).
The `runsc` of this release ran one rootless sandbox (`uname -r`, no GPU) with the options that the
template gives. The host had an NVIDIA driver that the release does not support.

| Options | Result |
| --- | --- |
| the defaults | the sandbox starts |
| nvproxy on, `compute,utility,graphics` | no start: `unsupported Nvidia driver version` |
| the same, and `--nvproxy-driver-version=latest` | the sandbox starts |
| nvproxy off, the capability `grafics` | no start: `invalid capability: "grafics"` |

No GPU workload ran, so the live check below stays necessary.

## Existing Tool Considered

`runsc` has the two flags, and the Ansible module `template` writes the file. No tool is built. The change
deletes the fixed file `files/runsc.toml`.
