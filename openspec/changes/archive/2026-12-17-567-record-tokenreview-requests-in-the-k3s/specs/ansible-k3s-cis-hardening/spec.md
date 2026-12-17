# Spec Delta

## ADDED Requirements

### Requirement: TokenReview rule uses authentication.k8s.io

`ansible/roles/k3s_server/templates/audit-policy.yaml.j2` SHALL render the first audit rule at level `Metadata` with a resource entry of group `authentication.k8s.io` and resources `["tokenreviews"]`, and a core group `""` resource entry with only `["secrets", "configmaps"]`, when `k3s_server_audit_security_events` is true.

#### Scenario: Render the audit policy with security events enabled

- **WHEN** `./tests/test-ansible-collection.sh` runs `ansible/tests/k3s_cis_hardening.yml` with `k3s_cis_hardening: true`
- **THEN** the rendered first rule has level `Metadata`, a resource entry with group `authentication.k8s.io` and resources `["tokenreviews"]`, and a core group entry with only `["secrets", "configmaps"]`, and the play exits 0

### Requirement: CIS hardening test checks TokenReview rule

`ansible/tests/k3s_cis_hardening.yml` SHALL assert that the rendered first rule includes the `authentication.k8s.io` entry with `["tokenreviews"]` and that the core group entry does not include `tokenreviews`.

#### Scenario: Run the CIS hardening test

- **WHEN** `./tests/test-ansible-collection.sh` runs `ansible/tests/k3s_cis_hardening.yml`
- **THEN** the play fails when the first rule lacks the `authentication.k8s.io` entry with `["tokenreviews"]` or the core group entry includes `tokenreviews`, and exits 0 when both hold

### Requirement: A TokenReview create writes a Metadata audit event

After the infra release that holds this change is applied to a K3s server with the `k3s_server` role, a TokenReview create SHALL write one audit event at level `Metadata` with no `requestObject` and no `responseObject` in the K3s audit log.

#### Scenario: Live TokenReview audit event after release

- **WHEN** after the release and the apply, an agent creates a TokenReview with `kubectl create -f -` and reads `/var/log/k3s-audit.log` with `jq`; start no earlier than the apply and no later than the end of the audit log retention window
- **THEN** the audit log holds one event for the TokenReview create with level `Metadata`, no `requestObject` and no `responseObject`
