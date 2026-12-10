# ansible-common-firewall Specification

## Purpose

The UFW rules that the role `common` of the collection `dan_petty.infra` adds to a Debian k3s node, and the traffic that they log.

## Requirements

### Requirement: The IPv6 multicast of the pods is dropped with no log line
The role `common` SHALL add the UFW route rule `deny` from any source to `ff02::/16`, in and out on the bridge that `common_k3s_bridge_interface` names, with a comment and with no `log` option. The rule SHALL be in `ufw6-user-forward`, so that UFW drops the frames before `ufw6-after-logging-forward` logs them. The role SHALL keep `net.bridge.bridge-nf-call-ip6tables: 1` and the UFW log level.

#### Scenario: The task of the role
- **WHEN** `tests/test-ansible-collection.sh` runs from the repository root
- **THEN** the test play `common_ufw_route` prints `ok`: the task list of the role has one route rule with `rule: deny`, with both interfaces from `common_k3s_bridge_interface`, `to_ip: ff02::/16` and a comment. The rule has no other option, such as a source address, `log` or `logging`, and its task has no task keyword, such as `when`

#### Scenario: The rule in UFW
- **WHEN** the role runs on a node with UFW and the default bridge
- **THEN** `ufw show added` lists `ufw route deny in on cni0 out on cni0 to ff02::/16 comment 'K3s pod IPv6 multicast'`, and a second run of the role reports no change

#### Scenario: A bridged frame writes no log line
- **WHEN** a pod on the bridge sends a router solicitation, an MLD report or a neighbor solicitation to `ff02::/16`, from `fe80::/10` or from `::`
- **THEN** the `DROP` rule of `ufw6-user-forward` counts the frame, and the `LOG` rule of `ufw6-after-logging-forward` does not

### Requirement: The bridge is a role variable
The role `common` SHALL take the bridge of the k3s pods from `common_k3s_bridge_interface`, with the default `cni0`, and SHALL declare it in `meta/argument_specs.yml`.

#### Scenario: The default and the argument spec
- **WHEN** `tests/test-ansible-collection.sh` runs from the repository root
- **THEN** the case `argument specs of the role common` prints `ok`, and the test play `common_ufw_route` finds `common_k3s_bridge_interface` equal to `cni0` with no play variable

### Requirement: The IPv4 traffic between the pods passes with no log line
The role `common` SHALL add the UFW route rule `allow` from `common_k3s_pod_cidr` to `common_k3s_pod_cidr`, with no interface, a comment and no `log` option, in `ufw-user-forward`. So UFW accepts a forwarded packet between pods before `ufw-after-logging-forward` logs it. A packet from a pod to an address outside the pod CIDR SHALL still reach the routed policy and its log line. The role SHALL keep the routed policy and the log level.

#### Scenario: The task of the role
- **WHEN** `tests/test-ansible-collection.sh` runs from the repository root
- **THEN** the test play `common_ufw_route` prints `ok`: the task list of the role has one route rule with `rule: allow`, with `from_ip` and `to_ip` both from `common_k3s_pod_cidr` and not `any`, and a comment. The rule has no other option, such as an interface, `log` or `logging`, and its task has no task keyword, such as `when`

#### Scenario: The rule in UFW
- **WHEN** the route tasks of the role run on a node with UFW and the default pod CIDR
- **THEN** `ufw show added` lists `ufw route allow from 10.42.0.0/16 to 10.42.0.0/16 comment 'K3s pod-to-pod traffic'`, and a second run reports no change

#### Scenario: A forwarded packet between pods writes no log line
- **WHEN** a pod sends UDP datagrams to port 53 of a pod in another `/24` of the pod CIDR, through the FORWARD chain of the node
- **THEN** the `ACCEPT` rule of `ufw-user-forward` counts the datagrams, and the `LOG` rule of `ufw-after-logging-forward` does not

#### Scenario: A forwarded packet to the uplink keeps its log line
- **WHEN** a pod sends UDP datagrams to port 53 of `192.0.2.2` through the FORWARD chain of the node
- **THEN** the `ACCEPT` rule of `ufw-user-forward` does not count the datagrams, and the `LOG` rule of `ufw-after-logging-forward` does
