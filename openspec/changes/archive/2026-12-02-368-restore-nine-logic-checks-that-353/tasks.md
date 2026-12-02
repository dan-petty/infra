# Tasks

## 1. Ansible tests

- [x] 1.1 Restore the gvisor server gate and the source checks of `gvisor_api_host` and `gvisor_node_name` in `ansible/tests/gvisor_defaults.yml`.
  - Verification: `$ tests/test-ansible-collection.sh`
- [x] 1.2 Add `ansible/tests/nvidia_opt_in_gates.yml` for the gates of `nvidia_driver_branch` and `nvidia_gpu_power_limit`.
  - Verification: `$ tests/test-ansible-collection.sh`

## 2. Shell tests

- [x] 2.1 Restore the rule order of `renovate/base.json` in `tests/test-renovate-presets.sh`.
  - Verification: `$ tests/test-renovate-presets.sh 2`
- [x] 2.2 Restore the images guard, `ignoreApplicationDifferences`, the ImageUpdater selector, the service-tenants generator and the values source in `tests/test-service-repos.sh`.
  - Verification: `$ tests/test-service-repos.sh 3`

## 3. Documents

- [x] 3.1 Update the test descriptions in `renovate/README.md` and `docs/service-repos.md`.
  - Verification: `$ tests/test-private-data-scan.sh`
