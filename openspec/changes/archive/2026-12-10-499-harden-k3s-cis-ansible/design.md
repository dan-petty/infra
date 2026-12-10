# Design

## Decisions

1. Gate CIS flags behind opt-in `k3s_cis_hardening` (default `false`) so existing consumers adopt the hardened profile deliberately without breaking upgrades.
2. Apply CIS sysctls via `ansible.posix.sysctl` to `/etc/sysctl.d/90-k3s-cis.conf` before deploying `protect-kernel-defaults: true`.
3. Merge CIS kubelet defaults beneath consumer `k3s_*_kubelet_config` and `k3s_*_kubelet_host_config` with `combine(..., recursive=True)` so consumer tuning takes precedence.

## Rejected alternatives

- **Enable `profile: cis` unconditionally on existing clusters**: rejected, because `ansible/roles/k3s_server/defaults/main.yml:13` serves kine/SQLite nodes and enabling `protect-kernel-defaults` without opt-in sysctl rollout would block k3s startup.
