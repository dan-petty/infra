# Proposal: stop the UFW block lines for IPv4 pod-to-pod traffic

## Why
The role `common` allows `common_k3s_pod_cidr` and `common_k3s_service_cidr` as incoming rules only, and its only route rule is the IPv6 multicast `deny` on the k3s bridge (#505). The routed policy of UFW stays deny. So an IPv4 packet from a pod to a pod, on the bridge `cni0` or across the flannel overlay `flannel.1`, gets no accept in the UFW chains. `ufw-after-logging-forward` writes a `[UFW BLOCK]` line for it, and then the k3s chain `FLANNEL-FWD`, which comes after the UFW chains, accepts it. The line says BLOCK for a packet that passes. On a consumer cluster, the k3s server node writes about 85,000 of these lines each day, most of them DNS queries of new pods to CoreDNS on another node (dan-petty/homelab#1211). They are more than 97% of the journal warning lines each day and hide the real UFW blocks.

## What Changes
- The role adds the route rule `ufw route allow from <pod CIDR> to <pod CIDR>` with the module `community.general.ufw`, with a comment, with no interface and with no `log` option.
- The test play `ansible/tests/common_ufw_route.yml` expects one IPv6 multicast `deny` route rule as before, and one new `allow` route rule from the pod CIDR to the pod CIDR. It checks the exact options of each rule, and that each route rule task has no task keyword.
- The role README and the argument specs of the role tell why the rule stops the lines. The README also tells that `KUBE-ROUTER-FORWARD` must come before the UFW chains on a node where k3s runs.
- The traffic does not change: `FLANNEL-FWD` accepts these packets now. A forwarded packet from a pod to an address outside the pod CIDR still goes to the routed policy and its log line. The UFW log level and the routed policy do not change.

## Capabilities
- `ansible-common-firewall` (modified): the new requirement for the IPv4 traffic between the pods, and the test scenario of the IPv6 multicast rule, which now selects the `deny` route rule by `rule` and checks its exact options.

## Impact
A consumer gets the rule when its pin of the collection moves to the release that holds this change, and the role runs on its nodes (dan-petty/homelab#1211). The rule adds one IPv4 route rule. The change fits one pull request.

## Acceptance criteria
- Test (dan-petty/infra), written first: `tests/test-ansible-collection.sh` passes. The test play `common_ufw_route` proves that the task list of role `common` has a route rule `allow` from `common_k3s_pod_cidr` to `common_k3s_pod_cidr`, with a comment and no `log` or `logging` option. The test proves that the destination is the pod CIDR, not `any`. The test also proves that the IPv6 multicast `deny` rule stays.
- The spec `ansible-common-firewall` and the README of role `common` name the new rule.
- A release tag holds the change, for dan-petty/homelab#1211 to take.

## Feasibility
Confirmed on 2026-12-10:

- At `main` (v0.39.0), `ansible/roles/common/tasks/main.yml:97-104` allows the pod and Service CIDRs as incoming rules only, and `:110-117` holds the only route rule. The test play `common_ufw_route` with the new asserts fails on the base: `common_allow_rules | length == 1` is false, with only the IPv6 `deny` rule.
- On the consumer cluster, Loki holds 3,560 `[UFW BLOCK]` lines with `IN=cni0` and `OUT=cni0` or `OUT=flannel.1` on the k3s server node in the hour to 2026-12-10 08:00 UTC.
- In a throwaway `debian:sid-slim` container with its own network namespace, UFW 0.36.2, ansible-core 2.22.1 and community.general 14.1.0, two pod namespaces, each in its own `/24` of the pod CIDR, and one uplink namespace (`192.0.2.2`) route through the container. UFW is enabled with its defaults (`Logging: on (low)`, `deny (routed)`), and a chain `FLANNEL-FWD` that accepts the pod CIDR is appended to FORWARD after the UFW chains, as k3s does. Each probe is 5 UDP datagrams to port 53. UFW accepts ICMP echo in `ufw-before-forward`, so a ping is no probe.
  - With no route rule of the role, pod to pod: the `LOG` rule of `ufw-after-logging-forward` counts 5 and `FLANNEL-FWD` accepts 5. This is the line for a packet that passes.
  - The route tasks of the role run two times: `changed=2`, then `changed=0`. `ufw show added` prints `ufw route allow from 10.42.0.0/16 to 10.42.0.0/16 comment 'K3s pod-to-pod traffic'`, and `iptables -S ufw-user-forward` prints `-A ufw-user-forward -s 10.42.0.0/16 -d 10.42.0.0/16 -j ACCEPT`.
  - With the rule, pod to pod: `ufw-user-forward` accepts 5, and the `LOG` rule and `FLANNEL-FWD` count 0. Pod to uplink: `ufw-user-forward` counts 0, the `LOG` rule counts 5 and `FLANNEL-FWD` accepts 5, as before.
- The NetworkPolicy controller that k3s embeds is kube-router. Its `ensureTopLevelChains` (`pkg/controllers/netpol/npc_iptables.go`, `serviceVIPPosition = 1`) keeps the jump from FORWARD to `KUBE-ROUTER-FORWARD` at position 1 and moves it back there at each sync. So it sees each packet before the UFW chains, and the new rule accepts only packets that NetworkPolicy has already passed.

## Existing Tool Considered
UFW route rules and the module `community.general.ufw` (GPL-3.0, maintained), which the role already uses for its other UFW rules. Its options `route`, `rule`, `from_ip`, `to_ip` and `comment` give the rule in one idempotent task. No code is built. This change deletes no code.
