# agentgateway controller

The permissions that the chart `agentgateway` (`helm/agentgateway/values.yaml`) does not grant: a
`Role` and a `RoleBinding` `agentgateway-controller-events` in namespace `agentgateway-system`.
They give the `ServiceAccount` `agentgateway` the verbs `create` and `patch` on core `events`.

With `rbac.gatewayNamespaces` set, chart 1.8.1 grants `events` only in those namespaces. The
controller then cannot record the Events of its leader election in its own namespace
(dan-petty/infra#589). Remove this base when the chart grants them.

Consumer: dan-petty/homelab, which includes the base in `k8s/agentgateway-system`.
