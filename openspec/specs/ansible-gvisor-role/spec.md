# ansible-gvisor-role Specification

## Purpose

Define how the role `dan_petty.infra.gvisor` configures the runtime `runsc` in containerd, and when the role accepts the runtime entry that containerd lists.

## Requirements

### Requirement: The runtime runsc gets the mount annotations of a pod

The containerd template of the role SHALL give the pod annotations `dev.gvisor.spec.mount.*` to the runtime `runsc`, and SHALL give no annotation `dev.gvisor.flag.*`.

#### Scenario: The template and the check name the same annotations

- **WHEN** `tests/test-ansible-collection.sh` runs `ansible/tests/gvisor_defaults.yml`
- **THEN** the play finds the list `gvisor_pod_annotations` of the role as the value of `pod_annotations` in the containerd template, and exits 0

### Requirement: The role accepts only the runtime entry that it sets

The role SHALL restart the node service, or stop with an error after the restart, when the entry of `runsc` in the output of `crictl info` has another runtime type, `ConfigPath` or `PodAnnotations` than the role sets.

#### Scenario: containerd still has the config of before

- **WHEN** the entry of `runsc` has the runtime type and the `ConfigPath` of the role, and `PodAnnotations` is `null`
- **THEN** the role does not accept the entry

#### Scenario: The entry passes the flags of runsc

- **WHEN** `PodAnnotations` of the entry is `["dev.gvisor.*"]`
- **THEN** the role does not accept the entry

#### Scenario: containerd has the config of the role

- **WHEN** the runtime type, the `ConfigPath` and `PodAnnotations` of the entry are the values of the role
- **THEN** the role accepts the entry
