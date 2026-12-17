# Design

## Context

See `proposal.md` — Why. The template `ansible/roles/k3s_server/templates/audit-policy.yaml.j2` renders an `audit.k8s.io/v1` Policy. When `k3s_server_audit_security_events` is true, the first rule is a `Metadata` rule with one resource entry for group `""` listing `secrets`, `configmaps` and `tokenreviews` (lines 9-12). The template is rendered by the role at `ansible/roles/k3s_server/tasks/main.yml:24-29` and tested offline by `ansible/tests/k3s_cis_hardening.yml`.

Sample source: https://kubernetes.io/docs/reference/config-api/apiserver-audit.v1/

## Goals / Non-Goals

- Goal: the rendered first rule matches TokenReview requests at `level: Metadata` under group `authentication.k8s.io`, while the core group entry covers only Secrets and ConfigMaps.
- Goal: the offline CIS hardening test asserts both the new group entry and the absence of `tokenreviews` from the core group entry.
- Non-goal: changing role defaults, tasks, log paths, retention, or the level of any other rule.
- Non-goal: editing dan-petty/homelab, whose spec `api-audit-log` and README are named in the issue's acceptance criteria; the refine block moves that work to dan-petty/homelab#1645 and it is listed under `## Workflow follow-up` of `tasks.md`.

## Decisions

- **Keep the first rule at `level: Metadata` and add a second resource entry `group: "authentication.k8s.io"`, `resources: ["tokenreviews"]`.** An `audit.k8s.io/v1` rule matches a request resource by its group, so a `tokenreviews` item under group `""` never matches `authentication.k8s.io/v1` TokenReviews. Keeping the level `Metadata` records only request metadata and no `requestObject`, which matters because a TokenReview request body holds the token under review.
- **Edit the existing first rule instead of adding a new rule.** The issue requires that the policy keeps its 5 rules (the three security-event rules, the optional namespace rule and the final `level: None` rule). Adding a separate rule would make six and change the rule order that the test indexes at `rendered_audit.rules[0]`, `[1]` and `[2]`.
- **Assert the entries by group in `ansible/tests/k3s_cis_hardening.yml`.** The test already renders the template with `k3s_cis_hardening: true` and parses it with `from_yaml`. Selecting the entries with `selectattr('group', 'equalto', ...)` and comparing the mapped `resources` lists to `[['tokenreviews']]` and `[['secrets', 'configmaps']]` asserts both the new entry and that the core entry no longer lists `tokenreviews`, without depending on the order of the resource entries.
- **Verify with the collection test script.** `./tests/test-ansible-collection.sh` builds the collection, installs it, and runs `ansible/tests/k3s_cis_hardening.yml` with the example inventory and no network. The CI job `Ansible` runs the same script, `ansible-lint` and the collection build.

## Rejected alternatives

- **Keep `tokenreviews` in the core group `""` entry and add a wildcard group `*`.** Rejected: the live K3s v1.37.3 read on 2026-12-16 found 47166 `POST` requests for `tokenreviews` and 0 TokenReview events in the audit log, because the core group does not match `authentication.k8s.io`; a wildcard entry would also record every API group at `Metadata`, far beyond the CIS control.
- **Raise the TokenReview entry to `level: Request`.** Rejected: `level: Request` records `requestObject`, and a TokenReview request body holds the token, so the audit log would store a credential. The issue requires `level: Metadata`.
- **Add a separate rule for `authentication.k8s.io/tokenreviews`.** Rejected: it changes the rule count from 5 to 6, contrary to the issue's fix, and shifts the rule indexes that the existing test reads.
- **Test the live cluster in CI.** Rejected: the CI runners have no K3s API server or `/var/log/k3s-audit.log`; the offline proof is the rendered-template assertion in the collection test, and the live proof is the post-merge agent check in `tasks.md`.

## Risks / Trade-offs

- A consumer that does not run the `k3s_server` role again after updating the collection pin keeps the old rendered policy on the node until its next play run; the role's systemd task restarts k3s only when the template changes. Mitigation: the post-merge agent check runs after the apply and reads the live audit log.
- Audit events for TokenReviews at `Metadata` record the `objectRef` and request metadata but no request or response body; an invalid token still produces an event, so the live check asserts the event's `level` and the absence of `requestObject` and `responseObject`, not a successful authentication result.

## Migration Plan

No migration is needed. A consumer gets the corrected policy when the `k3s_server` role next renders the template; the changed template triggers the existing k3s restart task. Rollback is the reverse edit of the one rule.

## Open Questions

None.
