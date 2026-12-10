# Design

## Decisions
- A UFW route rule with `rule: allow` accepts the packets in `ufw-user-forward`. The last rule of `ufw-before-forward` jumps to that chain, and the FORWARD chain reaches `ufw-after-logging-forward`, which writes the `[UFW BLOCK]` line, only after it. `ufw-framework(8)`: "Rules are evaluated as follows: before.rules first, user.rules next, and after.rules last".
- The source and the destination are both `common_k3s_pod_cidr`. The rule matches only traffic from a pod to a pod. A packet from a pod to the uplink, which the issue reads as a possible real block, still goes to the routed policy and its log line.
- The rule has no interface. A packet between two pods of one node goes in and out on the bridge `cni0`, and a packet to a pod of another node goes out on `flannel.1`. A rule with `interface_in` and `interface_out` would need one rule for each path and the name of the overlay device, which depends on the flannel backend.
- The task has no `log` option. That option adds a per-rule log; `logging` sets the global level. The global level and the routed policy do not change, so other blocked forwarded traffic is still logged.
- `FLANNEL-FWD` accepts each packet from or to the pod CIDR after the UFW chains now. So the rule changes the chain that accepts a pod-to-pod packet, not the verdict.
- kube-router keeps the jump to `KUBE-ROUTER-FORWARD` at position 1 of FORWARD (proposal, Feasibility). A packet that a NetworkPolicy rejects ends there, before the UFW chains. The role README tells the consumer to read the FORWARD chain of a node before it applies the role, because a node with another policy controller or a stale chain order can differ.
- The task comes after the IPv6 multicast rule and before the task that enables UFW, like the other rules of the role. UFW stores a rule while it is inactive and loads it at enable.
- The test play reads the task list of the source tree, as for the IPv6 rule, because a test play runs no task on a host. It selects the route rules by `rule` and checks that the `allow` rule has no interface, so a rule for one path only fails the test. A container check runs the tasks against UFW (tasks.md).

## Rejected alternatives
- `ufw default allow routed`. UFW then logs and drops no forwarded packet, also packets that are not pod traffic, and the pod traffic to the uplink loses its line.
- A rule with `interface_in: cni0` and `interface_out: cni0`, the form of the IPv6 rule. In the issue, almost all lines have `OUT=flannel.1`, so this rule does not stop them.
- A rule from the pod CIDR to `any`. It hides the lines of pod traffic to the uplink, which the issue wants to keep.
- `ufw logging off` or a lower level. It removes every other `[UFW BLOCK]` line too.
- Drop the lines in the log pipeline of the consumer. It hides the symptom at the reader and keeps the cause.
- A rule in `/etc/ufw/before.rules`. The role would then own a copy of a configuration file of the `ufw` package and merge it at each package update. The module adds a user rule and is idempotent.
