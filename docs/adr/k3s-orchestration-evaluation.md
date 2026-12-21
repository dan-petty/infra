# Keep the k3s roles of this repository

Status: accepted. Issue: dan-petty/infra#561.

## Question

Replace the k3s install code of `ansible/roles/k3s_server`, `ansible/roles/k3s_agent` and
`ansible/playbooks/configure_registries.yml` with the collection `k3s.orchestration` 1.3.0
([k3s-io/k3s-ansible](https://github.com/k3s-io/k3s-ansible/tree/1.3.0), Apache-2.0)?

## Decision

Do not adopt it now. Keep the 2 roles and the play.

## Reasons

1. **The plan goes blind on the control plane.** `devops infra plan` runs a play with
   `--check --diff`. The collection writes the server config and starts or restarts K3s only
   outside check mode (`roles/k3s_server/tasks/main.yml` lines 155-161, 179-184, 293-299 and
   318-323). So the plan shows no change of the API server arguments and no restart. The roles
   here show both. The server role also reads no join token in check mode. From the code, a plan
   of a cluster with no variable `token` then fails in the agent role
   (`roles/k3s_agent/tasks/main.yml` line 89). We did not run this.
2. **Each consumer pins it from git.** The collection is not on Ansible Galaxy, and its README
   installs it from a git URL. So it cannot be a version range in `ansible/galaxy.yml`, as the
   other dependencies are.
3. **It replaces little code.** The collection replaces the install and service tasks, about 27
   lines in each role. The CIS sysctls, the audit policy, the API server arguments, the kubelet
   drop-in and the join token read stay here, and they need a new layer that builds
   `server_config_yaml`.
4. **It has side effects that this cluster does not want.** See the table.

## Comparison

The paths are at tag 1.3.0 of the collection.

| Behaviour here | Does the collection cover it? |
| --- | --- |
| Install script, only when the K3s binary is absent | Partly. It downloads `/usr/local/bin/k3s-install.sh` only when K3s is absent or older (`k3s_agent/tasks/main.yml` lines 17-32), but it runs the script on each run (lines 35-49). A node that the roles here installed has no such file, so the first run fails without one more `get_url` task. |
| `registries.yaml`, then a serial restart | Partly. Only the role `prereq` writes the file (`prereq/tasks/main.yml` lines 339-351). That role also turns on IPv6 forwarding with no variable to stop it (lines 38-44), which by default stops a node that accepts router advertisements from accepting them. `configure_registries.yml` is no install code, so it can stay. |
| CIS 2.0 kernel sysctls | No. |
| API server, controller manager and scheduler arguments | Only as free YAML in `server_config_yaml`. |
| Audit policy and its profiles | No. One task here writes the file before the server role starts K3s. |
| Kubelet drop-in and CIS kubelet defaults | No. |
| Server config file mode `0600` | Yes, with `k3s_server_config_mode`. The default is `0644` (`k3s_server/defaults/main.yml` line 5). |
| Agent config file mode `0600` | No. The mode is fixed at `0644` (`k3s_agent/tasks/main.yml` lines 60-66). |
| Join token of an agent | Partly. It takes the token from the variable `token`, and from the server run of the same play run only when `token` is not set. A run of the agents alone needs the token read of the roles here. It writes the token into the env file (`k3s_agent/tasks/main.yml` lines 85-97). |
| Wait for the server node to report Ready | No. The server role waits for the API port only (`k3s_server/tasks/main.yml` lines 347-366). |
| One node at a time | No. `serial` is a play keyword, so the play of the consumer sets it. |
| Restart only on a change | Yes, by a fingerprint of the binary, the unit, the env file and the config files (`tasks/restart_needed.yml`). The first run restarts K3s on each node, because no node has the fingerprint file. |
| Check mode | No. It skips the server config, the install script and the service (reason 1). |
| Version pin that Renovate reads | Partly. A consumer pins a git tag in its `requirements.yml`, not a version range in `ansible/galaxy.yml` (reason 2). |
| A node that system-upgrade-controller moved past `k3s_version` | The roles here skip the install, because the binary exists. The collection downloads nothing, but it runs the install script again with `INSTALL_K3S_SKIP_DOWNLOAD`, which writes the unit and the env file again. |
| Administrator kubeconfig | Not done here. The server role can copy it to the control node and merge it into `~/.kube/config` (`k3s_server/tasks/main.yml` lines 222-261). |
| kubectl setup of the SSH user | Not done here. The server role does it unless `user_kubectl` is false (lines 383-415). |

## Cost estimate

| Choice | Now | Later |
| --- | --- | --- |
| Adopt | About 250,000 tokens and 3 hours of agent work, then a maintenance window that restarts K3s on each node | Collection updates through Renovate |
| Keep | 0 | The install and service tasks, about 55 lines, which call the maintained script of `https://get.k3s.io` |

The roles already call the upstream install script, so they hold no install logic of their own.
system-upgrade-controller does the upgrades.

## Rejected: adopt the server and agent roles alone

This leaves out `prereq`, keeps `configure_registries.yml` and sets `user_kubectl` to false. Reasons
1 to 3 stay.

## When to decide again

Decide again when one of these is true:

- A cluster needs more than 1 server (etcd quorum on a serial restart).
- A cluster needs an airgapped install.
- A release of the collection writes the server config and reports a restart in check mode.
