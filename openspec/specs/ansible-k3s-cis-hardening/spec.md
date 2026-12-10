# ansible-k3s-cis-hardening Specification

## Purpose

Define opt-in CIS 2.0 hardening controls in `dan_petty.infra.k3s_server` and `dan_petty.infra.k3s_agent` covering server flags, security audit policy, kubelet defaults, and kernel sysctls.

## Requirements

### Requirement: Opt-in CIS 2.0 K3s hardening in server and agent roles

`dan_petty.infra.k3s_server` and `dan_petty.infra.k3s_agent` MUST provide `k3s_cis_hardening` (default `false`) that enables `protect-kernel-defaults`, CIS kernel sysctls, CIS API server/controller-manager/scheduler flags, CIS kubelet defaults, and expanded security audit-policy rules when `true`.

#### Scenario: Offline Ansible collection tests verify default and hardened templates
- **WHEN** `tests/test-ansible-collection.sh` runs `ansible/tests/k3s_cis_hardening.yml`
- **THEN** default templates remain backwards-compatible and `k3s_cis_hardening: true` renders all CIS 2.0 flags, security audit rules, and merged kubelet defaults.
