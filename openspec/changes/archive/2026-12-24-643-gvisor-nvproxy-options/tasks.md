# Tasks

## 1. Add the nvproxy options

Kind: behavior.

- [x] 1.1 Add the failing cases for the defaults, the options with nvproxy on and the argument check
  - Verification: `$ tests/test-ansible-collection.sh`
- [x] 1.2 Add the two variables and the argument specs, and write `runsc.toml` from a template
  - Verification: `$ tests/test-ansible-collection.sh`

## 2. Documents

Kind: documents.

- [x] 2.1 Describe the options and their effect on each sandbox of the node
  - Verification: `$ grep -n "Use an NVIDIA GPU" ansible/roles/gvisor/README.md`

## Workflow follow-up

- Pending an agent after the release: set the two variables for the GPU node of the consumer, run the
  role on this node only, then start one canary pod with no GPU and one GPU pod of the RuntimeClass that
  needs `graphics`. Both must start in 2 minutes or less. When one does not start, set
  `gvisor_nvproxy_enabled` to `false`, run the role again and comment the evidence on #643.
