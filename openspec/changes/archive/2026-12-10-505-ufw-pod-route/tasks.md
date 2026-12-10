# Tasks

## 1. Behavior

- [x] 1.1 In the test play `ansible/tests/common_ufw_route.yml`, select the route rules by `rule`. Assert that the IPv6 multicast `deny` rule has its options and no other option. Assert one `allow` rule with `from_ip` and `to_ip` both from `common_k3s_pod_cidr`, a comment and no other option. Assert that each route rule task has no task keyword, such as `when`. The play fails on the base.
  - Verification: `$ tests/test-ansible-collection.sh`
- [x] 1.2 Add the route rule task from the pod CIDR to the pod CIDR to `ansible/roles/common/tasks/main.yml`
  - Verification: `$ tests/test-ansible-collection.sh`
- [x] 1.3 Lint the role and build the collection
  - Verification: `$ cd ansible && ansible-lint && ansible-galaxy collection build --output-path "$(mktemp -d)"`

## 2. Container check

- [x] 2.1 Run the route tasks against UFW in a container, as a repeatable manual check. Start a `debian:sid-slim` container with `--privileged`, install `ufw`, `iptables`, `iproute2` and `ansible-core`, and give it community.general. Write a play with the route tasks of `tasks/main.yml` and the defaults of the role. Run it two times: the first run reports `changed=2`, the second `changed=0`, and `ufw show added` lists `ufw route allow from 10.42.0.0/16 to 10.42.0.0/16 comment 'K3s pod-to-pod traffic'`. Set `net.ipv4.ip_forward=1`, and route two pod namespaces, each in its own `/24` of the pod CIDR, and one uplink namespace (`192.0.2.2/24`) through the container. Run `ufw --force enable`, then append a chain `FLANNEL-FWD` that accepts `-s 10.42.0.0/16` and `-d 10.42.0.0/16` to FORWARD. Send 5 UDP datagrams to port 53 with the UDP redirection of bash, because UFW accepts ICMP echo in `ufw-before-forward`. With no route rule, pod to pod: the `LOG` rule of `ufw-after-logging-forward` counts 5. With the rule, pod to pod: the `ACCEPT` rule of `ufw-user-forward` counts 5 and the `LOG` rule 0. With the rule, pod to uplink: the `LOG` rule counts 5 (`iptables -L <chain> -v -n -x`, after `iptables -Z`).

## 3. Documents

- [x] 3.1 Name the rule, its reason and the chain order to read before an apply on a node where k3s runs in `ansible/roles/common/README.md`
  - Verification: `$ grep -n -e 'ufw route allow from 10.42.0.0/16 to 10.42.0.0/16' -e 'KUBE-ROUTER-FORWARD' ansible/roles/common/README.md`
- [x] 3.2 Name the rule in the description of the role and of `common_k3s_pod_cidr` in `ansible/roles/common/meta/argument_specs.yml`
  - Verification: `$ grep -n 'forwarded IPv4 traffic' ansible/roles/common/meta/argument_specs.yml`

## Workflow follow-up

These steps run after the merge.

- Pending a person: the merge of this pull request, which is outside homelab. Then release-please makes the release tag, as README.md "Releases" tells.
- Pending an agent: dan-petty/homelab#1211 does these steps after the release. When a step fails again after 1 retry, the agent stops and comments the evidence on homelab#1211.
  1. Before the apply, read the FORWARD chain of the k3s server node and of 1 agent node with `sudo iptables -L FORWARD -v -n --line-numbers`. Quote both outputs in the homelab pull request that moves the pin. Replace the addresses first. Stop when `KUBE-ROUTER-FORWARD` is not before the first `ufw-` chain.
  2. Change 1 node at a time. Run `devops infra plan dan-petty/homelab ansible/playbooks/01_bootstrap.yaml --limit <node>`. Continue only when the plan has no disruptive change and its only changed task is the new route rule. Then run `devops infra apply dan-petty/homelab ansible/playbooks/01_bootstrap.yaml --plan <id> --limit <node> --auto-approve`. A new plan of the node shows no changed task, and `sudo ufw show added` lists the new route rule. A second agent checks the node with `devops infra status dan-petty/homelab`.
  3. Wait 24 hours after the apply on the last node. Count the `[UFW BLOCK]` lines with `IN=cni0` and `OUT=cni0` or `OUT=flannel.1` in Loki. The count is less than 10 for each node. `sum(increase(coredns_dns_responses_total{rcode="SERVFAIL"}[24h]))` is less than 200.
  4. When a limit of step 3 fails, undo the rule. A homelab pull request moves the pin back to the old release. It also adds a task of `community.general.ufw` with `delete: true` for the route rule `allow` from the pod CIDR to the pod CIDR. The agent applies it as in step 2, 1 node at a time. The only changed task of each plan is that task.
  5. A second agent compares the result with the acceptance criteria of homelab#1211 in one comment.
