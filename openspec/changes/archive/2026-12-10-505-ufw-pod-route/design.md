# Design

## Decisions
- A UFW route rule with `rule: allow` accepts the packets in `ufw-user-forward`. The last rule of `ufw-before-forward` jumps to that chain, and the FORWARD chain reaches `ufw-after-logging-forward`, which writes the `[UFW BLOCK]` line, only after it. `ufw-framework(8)`: "Rules are evaluated as follows: before.rules first, user.rules next, and after.rules last".
- The source and the destination are both `common_k3s_pod_cidr`. The rule matches only traffic from a pod to a pod. The issue reads a packet from a pod to the uplink as a possible real block. Such a packet still goes to the routed policy and its log line.
- The rule has no interface. A packet between two pods of one node goes in and out on the bridge `cni0`. A packet to a pod of another node goes out on `flannel.1`. A rule with `interface_in` and `interface_out` would need one rule for each path and the name of the overlay device. That name depends on the flannel backend.
- The task has no `log` option. That option adds a per-rule log; `logging` sets the global level. The global level and the routed policy do not change, so other blocked forwarded traffic is still logged.
- `FLANNEL-FWD` accepts each packet from or to the pod CIDR after the UFW chains now. So the rule changes the chain that accepts a pod-to-pod packet, not the verdict.
- kube-router keeps the jump to `KUBE-ROUTER-FORWARD` at position 1 of FORWARD (proposal, Feasibility). A packet that a NetworkPolicy rejects ends there, before the UFW chains. The role README tells the consumer to read the FORWARD chain of a node where k3s runs before it applies the role. A node with another policy controller or a stale chain order can differ. On a new node, the role runs before k3s, and the controller puts its jump at the top when it starts.
- The task comes after the IPv6 multicast rule and before the task that enables UFW, like the other rules of the role. UFW stores a rule while it is inactive and loads it at enable.
- A test play runs no task on a host. So the test play reads the task list of the source tree, as for the IPv6 rule. It selects the route rules by `rule` and checks the exact set of options of each rule. So a rule for one path only, a rule with `delete`, `proto` or `insert`, and a rule with an interface fail the test. A task keyword such as `when: false` is outside the options of the module. So the test also checks that each route rule task has only its name and the module. The test does not count all the route rules, because the acceptance criteria do not ask for a count. A new route rule of another kind must not fail the test. A container check runs the tasks against UFW (tasks.md).

## Rejected alternatives
- `ufw default allow routed`. UFW then logs and drops no forwarded packet, also packets that are not pod traffic, and the pod traffic to the uplink loses its line.
- A rule with `interface_in: cni0` and `interface_out: cni0`, the form of the IPv6 rule. In the issue, almost all lines have `OUT=flannel.1`, so this rule does not stop them.
- A rule from the pod CIDR to `any`. It hides the lines of pod traffic to the uplink, which the issue wants to keep.
- `ufw logging off` or a lower level. It removes every other `[UFW BLOCK]` line too.
- Drop the lines in the log pipeline of the consumer. It hides the symptom at the reader and keeps the cause.
- A rule in `/etc/ufw/before.rules`. The role would then own a copy of a configuration file of the `ufw` package and merge it at each package update. The module adds a user rule and is idempotent.
