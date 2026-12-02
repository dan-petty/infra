# ansible-common-reboot-state Specification

## Purpose

The reboot state that the update tasks of the Ansible role `common` print after a package upgrade, and the stat result of the reboot sentinel that the tasks keep for a consumer.

## Requirements

### Requirement: The reboot state tasks print only the sentinel state
The reboot state tasks of the role `common` SHALL print `Reboot required: yes` when the reboot sentinel file exists and `Reboot required: no` when it does not. The tasks SHALL print no request to a person to reboot the host. The tasks SHALL keep the stat result of the sentinel in `common_reboot_required_stat` and SHALL register the printed line in `common_reboot_advisory`.

#### Scenario: The sentinel exists
- **WHEN** `bash tests/test-ansible-collection.sh` runs from the repository root, and its case writes a sentinel file in a temporary folder and runs the reboot state tasks with the sentinel path set to that file
- **THEN** the case passes, the printed line is Reboot required: yes, the stat result names that file, and no line holds Reboot recommended

#### Scenario: The sentinel does not exist
- **WHEN** `bash tests/test-ansible-collection.sh` runs from the repository root, and its case removes the sentinel file and runs the reboot state tasks with the sentinel path set to that file
- **THEN** the case passes, the printed line is Reboot required: no, and no line holds Reboot recommended

### Requirement: The sentinel path is a role variable
The role `common` SHALL take the path of the reboot sentinel from `common_reboot_required_path`, whose default is `/var/run/reboot-required`, and SHALL declare the option in the entry points `main` and `reboot_state` of `meta/argument_specs.yml`.

#### Scenario: A path that the caller sets
- **WHEN** `bash tests/test-ansible-collection.sh` runs from the repository root, and its case sets `common_reboot_required_path` to a file in a temporary folder
- **THEN** the case passes, and the reboot state tasks read that file and no file of the system
