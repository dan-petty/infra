# Proposal: #615

## Why

A check-mode run of a converged host reports changed tasks, so a drift check of the host never becomes clean (dan-petty/homelab#1665).

## What Changes

- The role `nvidia` pins the SHA-256 checksum of the Container Toolkit signing key with the new variable `nvidia_container_toolkit_repo_gpg_checksum`.
- The tasks of the roles `nvidia` and `common` that only refresh the apt cache set `changed_when: false`.

## Capabilities

- `ansible-check-mode` (new): a check of a converged host reports no change for the apt and key tasks.

## Impact

A consumer that sets `nvidia_container_toolkit_repo_gpg` must also set the checksum. When NVIDIA publishes a new key file, a download fails until the checksum is the new one.

## Feasibility

The module code of ansible-core 2.22 gives the causes, which differ in part from the issue:

- `get_url` with no checksum sends a request with `If-Modified-Since`, the time of the file. In check mode it sends `HEAD` and compares an empty body with the file, so each answer other than 304 reads as a change. The key server publishes the same bytes with a newer `Last-Modified` time.
- `apt` with `update_cache` reports a change in check mode when a refresh is due.

On 2026-12-21 the key on four nodes had the pinned SHA-256. With the collection of this branch, a check-mode run of the `nvidia` play and of the bootstrap play of dan-petty/homelab on these four nodes reported `changed=0`.

## Existing Tool Considered

The options `checksum` of `get_url` and `changed_when` of a task. No new code.
