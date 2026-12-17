# Proposal

## Why

The first rule of `ansible/roles/k3s_server/templates/audit-policy.yaml.j2` lists `tokenreviews` in the core API group `""` (line 12), but TokenReview is in the group `authentication.k8s.io`. The rule therefore does not match a TokenReview request, no other rule matches it, and the policy records it at `level: None`, so the CIS audit control for TokenReviews is not in effect (#567). On a live K3s v1.37.3 server read on 2026-12-16, `apiserver_request_total{resource="tokenreviews",verb="POST"}` rose from 47092 to 47166 in less than 15 minutes while the audit log held 0 TokenReview events in 36464 events.

## What Changes

- In `ansible/roles/k3s_server/templates/audit-policy.yaml.j2`, remove `tokenreviews` from the core group `""` entry of the first rule and add a resource entry with group `authentication.k8s.io` and resources `["tokenreviews"]`. The core group entry lists only `["secrets", "configmaps"]`. The rule keeps `level: Metadata` because a TokenReview request body holds a token, and the policy keeps its 5 rules.
- In `ansible/tests/k3s_cis_hardening.yml`, extend the assertion for the hardened render so it requires the `authentication.k8s.io` entry with `["tokenreviews"]` and the core group entry with only `["secrets", "configmaps"]`.
- No role default, task or document of this repository changes: `ansible/roles/k3s_server/tasks/main.yml:24-29` already deploys the rendered template at `/etc/rancher/k3s/audit-policy.yaml` with mode `0600`, and `:75-82` restarts k3s when the template changes.
- The change fits one pull request.
- The change is not **BREAKING**: no role input changes, and a consumer that enables `k3s_cis_hardening` or `k3s_audit_security_events` gets the corrected policy on its next role run.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ansible-k3s-cis-hardening`: TokenReview rule uses authentication.k8s.io, CIS hardening test checks TokenReview rule, A TokenReview create writes a Metadata audit event.

## Impact

- Code: `ansible/roles/k3s_server/templates/audit-policy.yaml.j2`
- Tests: `ansible/tests/k3s_cis_hardening.yml`
- Consumers: K3s server nodes that set `k3s_cis_hardening: true` or `k3s_audit_security_events: true`, through a later release of the collection.
- No new tool, no new dependency.

## Feasibility

**Premise verdict:** holds

- `ansible/roles/k3s_server/templates/audit-policy.yaml.j2:11-12` holds the first rule with `group: ""` and `resources: ["secrets", "configmaps", "tokenreviews"]`; a search for `tokenreviews` over the tree finds only that line and the comment at line 8.
- The Kubernetes API reference places TokenReview in `authentication.k8s.io/v1`, and an `audit.k8s.io/v1` Policy matches the `group` of a resource entry against the group of the request resource. A resource entry in group `""` therefore cannot match a TokenReview request.
- The issue records a read on a live K3s v1.37.3 server on 2026-12-16: `kubectl api-resources` lists `tokenreviews` in `authentication.k8s.io/v1`; `apiserver_request_total{resource="tokenreviews",verb="POST"}` went from 47092 to 47166 in less than 15 minutes; the audit log held 36464 events (17618 ConfigMaps and 16515 Secrets) and 0 TokenReviews.
- Local baseline on this branch: `./tests/test-ansible-collection.sh` printed `53 of 53 cases passed`, and `(cd ansible && ansible-lint)` passed with 0 failures and 0 warnings in the production profile.
- `ansible/tests/k3s_cis_hardening.yml:35-65` renders the template with `k3s_cis_hardening: true` and asserts the first rule at lines 54-55, so the new assertions fail on the base and pass after the template edit.
- `ansible/roles/k3s_server/tasks/main.yml:24-29` deploys the template and `:75-82` restarts k3s when the registered result changed, so the next role run applies the corrected policy.

## Existing Tool Considered

No external tool or library covers this need: the alternatives check of 2026-12-16 found none, and the issue corrects one rule in the project's own `audit-policy.yaml.j2` template. The Kubernetes `audit.k8s.io/v1` Policy schema is the format that the template renders, and the existing Ansible test play with `tests/test-ansible-collection.sh` verifies the render. The change edits one rule and two assertions with no program to build, at a cost of a few lines of Jinja and YAML to keep and fix (about 10 minutes). The change deletes no internal code.

## Dependencies

None.
