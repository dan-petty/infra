# Tasks

## 1. Add the platform option

Kind: behavior.

- [x] 1.1 Add the failing cases for the default, the platform `kvm`, a missing device and an unknown platform
  - Verification: `$ tests/test-ansible-collection.sh`
- [x] 1.2 Add the variable, the argument spec, the device check and the key of `runsc.toml`
  - Verification: `$ tests/test-ansible-collection.sh`

## 2. Documents

Kind: documents.

- [x] 2.1 Tell when to use `kvm` and how to go back
  - Verification: `$ grep -n "Choose the platform" ansible/roles/gvisor/README.md`

## Workflow follow-up

- Pending an agent after the release: set `gvisor_platform: kvm` for one physical node of the consumer, run the
  role on this node only, start one canary pod, then measure the same commands with `runc` and `runsc`. When
  the canary pod does not start, or the commands take over 25% more time than with `runc`, set `systrap`, run
  the role again and write the evidence on dan-petty/devops-cli#11325.
