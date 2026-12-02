# Tasks

## 1. Ansible and chart tests

- [x] 1.1 Delete `ansible/tests/common_defaults.yml` and `ansible/tests/nvidia_defaults.yml`, and compare the gates and the sources in `ansible/tests/gvisor_defaults.yml` and `ansible/tests/nvidia_opt_in_gates.yml`.
  - Verification: `$ ansible-playbook -i ansible/tests/inventory/example ansible/tests/gvisor_defaults.yml`
- [x] 1.2 Remove the default cases of `charts/service-tenant/tests/limitrange_test.yaml` and `charts/example/tests/configmap_test.yaml`.
  - Verification: `$ helm unittest charts/service-tenant charts/example`

## 2. Shell tests

- [x] 2.1 Remove the seven value cases of `tests/test-renovate-presets.sh`, and add the case for the order of the group rules.
  - Verification: `$ tests/test-renovate-presets.sh 2`
- [x] 2.2 Replace the 13 value cases of `tests/test-service-repos.sh` with cases that compare two sources.
  - Verification: `$ tests/test-service-repos.sh 3`

## 3. Documents

- [x] 3.1 Update `renovate/README.md`, `docs/service-repos.md` and the specs `renovate-copier`, `renovate-schedule` and `common-default-target`.
  - Verification: `$ openspec validate --specs --strict`
