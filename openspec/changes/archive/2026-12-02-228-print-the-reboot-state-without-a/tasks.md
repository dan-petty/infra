# Tasks

## 1. Print the reboot state from a task file and a test play

Kind: other. Reads: `ansible/roles/common/tasks/update.yml`, `ansible/roles/common/defaults/main.yml`, `ansible/roles/common/meta/argument_specs.yml`, `ansible/tests/common_default_target.yml`, `tests/test-ansible-collection.sh`. Changes: `ansible/tests/common_update_reboot_state.yml` (new), `ansible/roles/common/tasks/reboot_state.yml` (new), `ansible/roles/common/tasks/update.yml`, `ansible/roles/common/defaults/main.yml`, `ansible/roles/common/meta/argument_specs.yml`.

- [x] 1.1 Write the test play `ansible/tests/common_update_reboot_state.yml` first: it runs on localhost, sets `common_reboot_required_path` to a file in a temporary folder, and asserts `Reboot required: yes`, the stat result and the register with the file, then `Reboot required: no` without it. Then add `ansible/roles/common/tasks/reboot_state.yml`, include it at the end of `ansible/roles/common/tasks/update.yml`, and add the variable `common_reboot_required_path` to the defaults and to the entry points `main` and `reboot_state` of the argument specs.
  - Verification: `$ bash tests/test-ansible-collection.sh` prints `ok   test play common_update_reboot_state` and `$ git grep -n -e 'Reboot recommended' -e 'Reboot Required' ansible/` prints no line

## 2. Document the reboot state line and its variable

Kind: other. Reads: `ansible/roles/common/README.md`. Changes: `ansible/roles/common/README.md`.

- [x] 2.1 Add the variable row, the list entry and the section Reboot state to `ansible/roles/common/README.md`
  - Verification: `$ git grep -n 'common_reboot_required_path' ansible/roles/common/README.md` prints a line
