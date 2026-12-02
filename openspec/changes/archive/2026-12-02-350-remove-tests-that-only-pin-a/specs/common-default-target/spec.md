## MODIFIED Requirements

### Requirement: The role changes the default target only on a host that sets it
The role `common` SHALL link `common_default_target_link` to `/usr/lib/systemd/system/<common_default_target>` when the host sets `common_default_target`, and SHALL write no link when the host does not set it. Its defaults SHALL leave `common_default_target` not set and `common_display_manager_stop` false.

#### Scenario: The defaults
- **WHEN** the test play `ansible/tests/common_default_target.yml` runs the tasks `default_target` with the defaults of the role
- **THEN** the role writes no link and stops no display manager

#### Scenario: No target set
- **WHEN** the test play `ansible/tests/common_default_target.yml` runs the tasks `default_target` with no `common_default_target`
- **THEN** the link task skips and the link path does not exist

#### Scenario: A target set
- **WHEN** the test play runs the tasks `default_target` with `common_default_target: graphical.target`, and then a second time
- **THEN** the first run reports a change, the link points at `/usr/lib/systemd/system/graphical.target`, and the second run reports no change

#### Scenario: Check mode
- **WHEN** the test play runs the tasks `default_target` in check mode with `multi-user.target` over a link to `graphical.target`
- **THEN** the link task reports a change, and the link still points at `/usr/lib/systemd/system/graphical.target`
