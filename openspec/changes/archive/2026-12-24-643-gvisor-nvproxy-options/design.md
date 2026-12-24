# Design

## Decisions

- **Both keys are always in the file.** The allowed capabilities also apply when `runsc` turns nvproxy on
  by itself, so the file does not hide a value that a play sets.
- **The argument check knows the capability names of `runsc`.** `runsc` stops at a name that it does not
  know, so one bad name stops each sandbox of the node, and the checks of the role pass. The names are the
  same in the releases 20261109.0 and 20261207.0.
- **The template also reads a string.** The argument check accepts `compute,utility` for a list, and
  Ansible does not change the variable. A plain `join` would write `c,o,m,p,u,t,e` and so on.

## Rejected alternatives

- **No variable for nvproxy, because `runsc` calls the flag a legacy flag:** `runsc` turns nvproxy on by
  itself only from the spec of the first container of the sandbox (`registerFilesystems` in
  `runsc/boot/loader.go`). In a pod, that is the pause container, which has no GPU device.
- **The annotation `dev.gvisor.internal.nvproxy` on the pod:** containerd does not give it to `runsc`,
  because the role passes only `dev.gvisor.spec.mount.*`. With it, each pod could open the driver.
- **TOML booleans and arrays:** the shim decodes the table as a map of strings.
- **A check of the driver version in the role:** the role would need the driver before the runtime. The
  README tells how to compare the versions, and the canary pod shows the fault.
