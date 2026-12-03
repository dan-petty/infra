## MODIFIED Requirements

### Requirement: The role stops the display manager only when the host asks for it
The role `common` SHALL stop `display-manager.service` only when `common_display_manager_stop` is true, `common_default_target` is `multi-user.target` and `ansible.builtin.service_facts` lists the unit with a status other than `not-found`. The role SHALL keep the unit enabled.

#### Scenario: No stop asked
- **WHEN** the test play runs the tasks `default_target` with `multi-user.target` and the default `common_display_manager_stop`
- **THEN** the stop task skips

#### Scenario: The graphical target
- **WHEN** the test play runs the tasks `default_target` with `graphical.target` and `common_display_manager_stop: true`
- **THEN** the stop task skips

#### Scenario: A host where the display manager runs
- **WHEN** an agent runs the role in check mode with `multi-user.target` and `common_display_manager_stop: true` on a host where `display-manager.service` is active
- **THEN** the live check shows the task "Stop the display manager" as changed
