# Design

## Decisions

A base of its own, which the consumer includes in the namespace of the controller.

## Rejected alternatives

- Add `agentgateway-system` to `rbac.gatewayNamespaces`: the chart then also grants writes of Secrets and
  Deployments there.
- A change of the values template: a values file cannot add an object.
