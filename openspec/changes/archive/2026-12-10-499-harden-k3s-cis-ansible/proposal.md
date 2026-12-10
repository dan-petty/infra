# Proposal: #499

## Why

In `dan_petty.infra`, `ansible/roles/k3s_server` audits only ConfigMaps in selected namespaces, writes `/etc/rancher/k3s/config.yaml` with mode `0644`, and omits CIS 2.0 API server, controller-manager, scheduler, kubelet, and kernel sysctl controls (#499).

## What Changes

Adds opt-in CIS 2.0 hardening (`k3s_cis_hardening`) to `ansible/roles/k3s_server` and `ansible/roles/k3s_agent`, tightens `/etc/rancher/k3s/config.yaml` to mode `0600`, applies CIS sysctls (`protect-kernel-defaults`), expands `audit-policy.yaml.j2`, merges CIS kubelet defaults, and adds `ansible/tests/k3s_cis_hardening.yml`. This change fits one pull request.

## Capabilities

### New Capabilities

- `ansible-k3s-cis-hardening`: opt-in CIS 2.0 server, agent, kubelet, kernel sysctl, and security audit-policy controls in `dan_petty.infra`.

## Impact

- `ansible/roles/k3s_server/`, `ansible/roles/k3s_agent/`, `ansible/tests/k3s_cis_hardening.yml`.

## Feasibility

Verified locally with `ansible-lint` (0 errors, 0 warnings, production profile), `tests/test-ansible-collection.sh` (53 of 53 cases passed), `yamllint --strict`, and `gitleaks`.

## Existing Tool Considered

Native K3s CIS 2.0 configuration flags, Kubernetes `audit.k8s.io/v1`, `KubeletConfiguration`, and `ansible.posix.sysctl` cover every requirement without custom tooling.
