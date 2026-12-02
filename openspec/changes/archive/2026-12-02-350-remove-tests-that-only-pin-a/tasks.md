# Tasks

## 1. Ansible and chart tests

- [x] 1.1 Delete `ansible/tests/common_defaults.yml` and `ansible/tests/nvidia_defaults.yml`, and trim `ansible/tests/gvisor_defaults.yml`.
  - Verification: `$ ansible-playbook -i ansible/tests/inventory/example ansible/tests/gvisor_defaults.yml`
- [x] 1.2 Remove the default cases of `charts/service-tenant/tests/limitrange_test.yaml` and `charts/example/tests/configmap_test.yaml`.
  - Verification: `$ helm unittest charts/service-tenant charts/example`

## 2. Shell tests

- [x] 2.1 Remove the seven value cases of `tests/test-renovate-presets.sh`.
  - Verification: `$ tests/test-renovate-presets.sh 2`
- [x] 2.2 Remove the 13 value cases of `tests/test-service-repos.sh`.
  - Verification: `$ tests/test-service-repos.sh 3`

## 3. Documents

- [x] 3.1 Update `renovate/README.md`, `docs/service-repos.md` and the specs `renovate-copier`, `renovate-schedule` and `common-default-target`.
  - Verification: `$ openspec validate --specs --strict`
