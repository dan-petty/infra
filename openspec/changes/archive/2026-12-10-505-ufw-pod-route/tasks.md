# Tasks

## 1. Behavior

- [x] 1.1 In the test play `ansible/tests/common_ufw_route.yml`, select the route rules by `rule`, expect two of them, keep the asserts of the IPv6 multicast `deny` rule, and assert one `allow` rule with `from_ip` and `to_ip` both from `common_k3s_pod_cidr`, no interface, a comment and no `log` or `logging` option. The play fails on the base.
  - Verification: `$ tests/test-ansible-collection.sh`
- [x] 1.2 Add the route rule task from the pod CIDR to the pod CIDR to `ansible/roles/common/tasks/main.yml`
  - Verification: `$ tests/test-ansible-collection.sh`
- [x] 1.3 Lint the role and build the collection
  - Verification: `$ cd ansible && ansible-lint && ansible-galaxy collection build --output-path "$(mktemp -d)"`

## 2. Container check

- [x] 2.1 Run the route tasks against UFW in a container, as a repeatable manual check. Start a `debian:sid-slim` container with `--privileged`, install `ufw`, `iptables`, `iproute2` and `ansible-core`, and give it community.general. Write a play with the route tasks of `tasks/main.yml` and the defaults of the role, and run it two times: the first run reports `changed=2`, the second `changed=0`, and `ufw show added` lists `ufw route allow from 10.42.0.0/16 to 10.42.0.0/16 comment 'K3s pod-to-pod traffic'`. Set `net.ipv4.ip_forward=1`, and route two pod namespaces, each in its own `/24` of the pod CIDR, and one uplink namespace (`192.0.2.2/24`) through the container. Run `ufw --force enable`, then append a chain `FLANNEL-FWD` that accepts `-s 10.42.0.0/16` and `-d 10.42.0.0/16` to FORWARD. Send 5 UDP datagrams to port 53 with the UDP redirection of bash, because UFW accepts ICMP echo in `ufw-before-forward`. With no route rule, pod to pod: the `LOG` rule of `ufw-after-logging-forward` counts 5. With the rule, pod to pod: the `ACCEPT` rule of `ufw-user-forward` counts 5 and the `LOG` rule 0; pod to uplink: the `LOG` rule counts 5 (`iptables -L <chain> -v -n -x`, after `iptables -Z`).

## 3. Documents

- [x] 3.1 Name the rule, its reason and the chain order to read before an apply in `ansible/roles/common/README.md`
  - Verification: `$ grep -n -e 'ufw route allow from 10.42.0.0/16 to 10.42.0.0/16' -e 'KUBE-ROUTER-FORWARD' ansible/roles/common/README.md`

## Workflow follow-up

These steps run after the merge.

- Pending a person: the merge of this pull request, which is outside homelab. Then release-please makes the release tag, as README.md "Releases" tells.
- Pending an agent: after the release, dan-petty/homelab#1211 moves the pin of the collection and, before the apply, reads the FORWARD chain of the k3s server node and of one agent node with `sudo iptables -L FORWARD -v -n --line-numbers`. It stops when `KUBE-ROUTER-FORWARD` is not before the first `ufw-` chain. Then it runs the bootstrap play on each node two times: `sudo ufw show added` lists the new route rule, and the second run reports no change. 24 hours later, the LogQL count of `[UFW BLOCK]` lines with `IN=cni0` and `OUT=cni0` or `OUT=flannel.1` is less than 10 for each node, and `sum(increase(coredns_dns_responses_total{rcode="SERVFAIL"}[24h]))` is less than 200.
