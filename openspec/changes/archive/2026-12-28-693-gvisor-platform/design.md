# Design

## Decisions

- **One value for each node.** The shim reads `runsc.toml` for each sandbox of the node, so `host_vars` select
  the platform of a node.
- **The role checks the KVM device.** Without the device, no sandbox starts, and the checks of containerd and
  the kubelet still pass.
- **The check reads `/sys/class/misc/kvm`.** The kernel has this entry exactly when the KVM module registered
  the device.
- **The default stays `systrap`.** It works on each host, also in a virtual machine.

## Rejected alternatives

- **Select `kvm` when the device exists:** a virtual machine with nested virtualization has the device, and
  gVisor does not recommend `kvm` there.
- **A second runtime handler for `kvm`:** it needs a change of the containerd template, a restart of the node
  service and one more RuntimeClass.
- **The platform `ptrace`:** gVisor replaced it with `systrap`.
