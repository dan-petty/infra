# Proposal

## Why

The update tasks of the collection print a line that asks a person to reboot the host (#228). kured reboots each such node in a window, so the request misleads the operator. The homelab play only imports the play of the collection, so homelab cannot change the text.

## What Changes

- The new task file `ansible/roles/common/tasks/reboot_state.yml` holds the stat of the reboot sentinel and a debug task that prints `Reboot required: yes` or `Reboot required: no`, and `ansible/roles/common/tasks/update.yml` includes it after the package upgrade.
- The debug task keeps the stat result in `common_reboot_required_stat` and registers the printed line in `common_reboot_advisory`, so a consumer keeps the result that it reads today.
- `ansible/roles/common/defaults/main.yml` gives `common_reboot_required_path` the default `/var/run/reboot-required`, and `ansible/roles/common/meta/argument_specs.yml` declares the option in the entry points `main` and `reboot_state`; the entry point `reboot_state` declares only that option.
- The new test play `ansible/tests/common_update_reboot_state.yml` runs the reboot state tasks on localhost with a temporary sentinel, asserts both printed lines, the stat result, the two registers and the default of `common_reboot_required_path`, and needs no root and no change to the system.
- `ansible/roles/common/README.md` documents the variable, the printed line, and that kured reboots a node in a window.
- The change lands as a `fix` commit, so release-please makes the patch release that Renovate pins in homelab.
- The change fits one pull request.

## Capabilities

### New Capabilities

- `ansible-common-reboot-state`: The reboot state tasks print only the sentinel state, The sentinel path is a role variable

### Modified Capabilities

None.

## Impact

- Code: `ansible/tests/common_update_reboot_state.yml`, `ansible/roles/common/tasks/reboot_state.yml`, `ansible/roles/common/tasks/update.yml`, `ansible/roles/common/defaults/main.yml`, `ansible/roles/common/meta/argument_specs.yml`
- Documents: `ansible/roles/common/README.md`

## Feasibility

- The probes answer, word for word, The path `ansible/roles/common/tasks/update.yml` is a file of the staging commit., so the task file of the issue exists at the staged commit.
- The probes answer, word for word, The path `09_system_update.yml` is no file at the root of the staging commit. These files of the commit are candidates: `ansible/playbooks/09_system_update.yml`. No commit in the history deleted or renamed it., so the play of the issue is `ansible/playbooks/09_system_update.yml`.
- `read_file` of `ansible/playbooks/09_system_update.yml` showed `ansible/playbooks/09_system_update.yml:23:tasks_from: update.yml`, and `read_file` of `ansible/roles/common/tasks/main.yml` showed `ansible/roles/common/tasks/main.yml:40:ansible.builtin.include_tasks: update.yml`, so the play of the issue and the role run the edited task file.
- `read_file` of `ansible/roles/common/tasks/update.yml` showed `ansible/roles/common/tasks/update.yml:26:path: /var/run/reboot-required` and `ansible/roles/common/tasks/update.yml:27:register: common_reboot_required_stat`, so the stat reads the sentinel and keeps its result in that register.
- The same read showed `ansible/roles/common/tasks/update.yml:37:Reboot Required: {{ 'YES (Reboot recommended to apply kernel/system updates)'` and `ansible/roles/common/tasks/update.yml:38:if common_reboot_required_stat.stat.exists else 'NO (System running on current kernel)' }}`, so the debug task prints the request that the issue reports.
- `references` with `common_reboot_required_stat` answered `References to 'common_reboot_required_stat': files 1, lines 2.` and named only `ansible/roles/common/tasks/update.yml` at lines 27 and 38, and `references` with `reboot-required` answered `References to 'reboot-required': files 1, lines 1.` and named only that file at line 26, so group 1 changes the one file that holds them.
- The review finding said the default case reads the sentinel path from a stat result of a missing file, which gives only `exists: false`. The case now imports the role with `when: false` and asserts the variable, as `ansible/tests/common_defaults.yml:10:ansible.builtin.import_role:` and `ansible/tests/common_defaults.yml:12:when: false` load the defaults with no task run, and as `ansible/tests/common_defaults.yml:26:common_default_target_link == '/etc/systemd/system/default.target'` asserts a default of the same role.
- The new case asserts the default of `common_reboot_required_path`, and it writes no file of the system, so the CI runner needs no root and no `/var/run/reboot-required`.
- `read_file` of `ansible/roles/common/defaults/main.yml` showed `ansible/roles/common/defaults/main.yml:61:common_system_upgrade_clean: true` and `ansible/roles/common/defaults/main.yml:66:common_default_target_link: "/etc/systemd/system/default.target"`, so the new role variable goes after the upgrade variables, next to the test path of the same role.
- `read_file` of `ansible/roles/common/meta/argument_specs.yml` showed `ansible/roles/common/meta/argument_specs.yml:145:default_target:` and `ansible/roles/common/meta/argument_specs.yml:144:description: The link that sets the systemd default target. A test sets a temporary path.`, so the file gives one entry point for each task file, and a test path is the shape that the role uses today.
- `read_file` of `ansible/tests/common_default_target.yml` showed `ansible/tests/common_default_target.yml:9:hosts: localhost` and `ansible/tests/common_default_target.yml:30:suffix: .default-target`, so a test play of this collection runs on localhost with a temporary folder.
- `read_file` of `tests/test-ansible-collection.sh` showed `tests/test-ansible-collection.sh:98:for test in "$root"/ansible/tests/*.yml; do` and `tests/test-ansible-collection.sh:99:check "test play $(basename "$test" .yml)" ansible-playbook -i "$inventory" "$test"`, so the script runs each test play of `ansible/tests/` and needs no change.
- The same read showed `tests/test-ansible-collection.sh:92:check "argument specs of the role $name" ansible-doc -t role "dan_petty.infra.$name"`, so the script checks the argument specs that group 1 extends.
- `search_code` of `test-ansible-collection.sh` under `.github/workflows` showed `.github/workflows/ci.yml:381:run: tests/test-ansible-collection.sh`, so the Ansible CI job runs the script that runs the new test play.
- `read_file` of `ansible/roles/common/README.md` showed `ansible/roles/common/README.md:19:| Variable | Default | Content |` and `ansible/roles/common/README.md:41:## Default target`, so group 2 adds a row to the variable table and a section after the section of the default target.
- `list_files` of the repository root returned 31 entries and none of them is `src`, so no behavior group can change a Python file here and every group of this plan is `other`.
- The probes answer, word for word, The path `ansible/tests/common_update_reboot_state.yml` is no file of the staging commit. No commit in the history deleted or renamed it., so the plan creates that test play and no commit held it.
- The probes answer, word for word, The path `common_reboot_advisory.msg` is no file of the staging commit., so the register name `common_reboot_advisory` is new and no file of the commit holds it.
- The probes answer, word for word, Not probed, the bound of 10 commands is reached:, and they list `ansible.builtin.debug`, `ansible.builtin.stat` and `ansible/roles/common/tasks/reboot_state.yml` as the identifiers that the run did not probe.
- Each scenario of the spec delta names the command `bash tests/test-ansible-collection.sh`, a program with its argument, and names no bare file path, so a reader runs the same suite that `tests/test-ansible-collection.sh:99:check "test play $(basename "$test" .yml)" ansible-playbook -i "$inventory" "$test"` runs.
- The premise that the homelab play only imports the play of the collection is not checked: this repository holds no file of dan-petty/homelab, and the run `make update` of homelab is not checked.
- Precondition of `bash tests/test-ansible-collection.sh`: a checkout of the repository with the environment of `uv sync --frozen`, and no client of a service and no network.
- Precondition of `uv run devops ci docs`: a checkout of the repository and the `devops` client of the image, and no network.
- Precondition of `git grep -n -e 'Reboot recommended' ansible/` in the process: a checkout of the repository, and no client of a service and no network.
- Runner capability: `bash` is an image tool and `ansible-core` is `NOT_IN_RUNNER` with the reason No gate row, hook or job of the gate starts Ansible. Only `devops infra` starts it, on a workstation., so the pod runs no play and the process of group 1 runs on a workstation and in the Ansible CI job.
- Failure class of the process of group 1: the script prints `FAIL test play common_update_reboot_state` with the output of the play and exits with status 1, and `ansible-lint` exits with a status other than 0.
- Runner capability: `uv run devops ci docs` runs in the pod with the `devops` client, and its failure class is a status other than 0 of the docs check.
- Runner capability: `git` is an image tool, and the step `git grep` exits with status 1 and prints no line when no file holds the text.
- The plan calls no function whose arguments need a checkout, a client or a network.
- The plan relies on no integer constant of the staged tree, so `constant_claims` is empty.

## Existing Tool Considered

ansible-core (ansible/ansible, GPL-3.0, in use, last activity 2026-11-23): `ansible.builtin.stat` reads the sentinel and `ansible.builtin.debug` prints its state, and the update tasks already use both. The change edits one message, moves two tasks and adds one test play, so it builds no code of its own.

## Dependencies

None.
