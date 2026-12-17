# Tasks

## 1. Record TokenReview requests under authentication.k8s.io

Kind: behavior. Reads: `ansible/roles/k3s_server/templates/audit-policy.yaml.j2`, `ansible/tests/k3s_cis_hardening.yml`. Changes: `ansible/tests/k3s_cis_hardening.yml`, `ansible/roles/k3s_server/templates/audit-policy.yaml.j2`.

- [x] 1.1 In `ansible/tests/k3s_cis_hardening.yml`, in the `ansible.builtin.assert` task "Check CIS 2.0 server config, audit policy, and kubelet merge when enabled" (lines 45-65), add to the `that` list after line 55: `(rendered_audit.rules[0].resources | selectattr('group', 'equalto', 'authentication.k8s.io') | map(attribute='resources') | list) == [['tokenreviews']]` and `(rendered_audit.rules[0].resources | selectattr('group', 'equalto', '') | map(attribute='resources') | list) == [['secrets', 'configmaps']]`. Keep the existing assertions. On the base the new assertions fail because line 12 lists `tokenreviews` in the core group and there is no `authentication.k8s.io` entry, so the first verification command passes on the base because the script exits non-zero. This covers the scenarios `Render the audit policy with security events enabled` and `Run the CIS hardening test`.
  - Verification: `$ ! ./tests/test-ansible-collection.sh`
  - Verification: `$ ansible-lint ansible/tests/k3s_cis_hardening.yml`
- [x] 1.2 In `ansible/roles/k3s_server/templates/audit-policy.yaml.j2`, replace lines 10-12 under the first rule so the `resources` list has two entries: `- group: ""` with `resources: ["secrets", "configmaps"]` and `- group: "authentication.k8s.io"` with `resources: ["tokenreviews"]`. Keep `level: Metadata`, the comment at line 8, and every other rule unchanged, so the policy keeps its 5 rules. After the edit the new assertions pass and the script prints `53 of 53 cases passed`.
  - Verification: `$ ./tests/test-ansible-collection.sh`

## 2. Run the checks of the changed files

Kind: other (checks).

- [x] 2.1 Run the commands of the CI jobs whose files this change touches, and the private-data guard: `(cd ansible && ansible-lint)` passes with 0 failures and 0 warnings, `./tests/test-ansible-collection.sh` prints `53 of 53 cases passed`, `yamllint --strict ansible/tests/k3s_cis_hardening.yml` exits 0, and `scripts/private-data-scan.sh dir .` exits 0.
  - Verification: `$ ./tests/test-ansible-collection.sh && (cd ansible && ansible-lint) && yamllint --strict ansible/tests/k3s_cis_hardening.yml && scripts/private-data-scan.sh dir .`
- [x] 2.2 Validate the OpenSpec change in strict mode, with no ERROR or INFO line.
  - Verification: `$ openspec validate 567-record-tokenreview-requests-in-the-k3s --strict`

## Workflow follow-up

- Pending a person: merge the pull request of this item in `dan-petty/infra`.
- Pending an agent: after the infra release that holds this change is applied to the K3s server by the `k3s_server` role, on that server run `printf '%s\n' '{"apiVersion":"authentication.k8s.io/v1","kind":"TokenReview","spec":{"token":"example-placeholder-value"}}' | kubectl create -f -`, then run `sudo jq -c 'select(.objectRef.resource == "tokenreviews" and .verb == "create")' /var/log/k3s-audit.log | tail -1`, and post one comment on #567 with the result: one event whose `level` is `Metadata` and which has no `requestObject` and no `responseObject`. Start no earlier than the apply and no later than the end of the audit log retention window (`audit-log-maxage=30` days in `ansible/roles/k3s_server/templates/k3s-config.yaml.j2:31`). One retry, then stop and comment the evidence. A second agent in a separate session posts one comment that compares the result with the acceptance criteria of #567. This covers the scenario `Live TokenReview audit event after release`.
- dan-petty/homelab#1645 names TokenReviews again in the spec `api-audit-log` and in the section "API Audit Log" of the `README.md` of dan-petty/homelab, after the release and the apply.
