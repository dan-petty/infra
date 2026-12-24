# Design

## Decisions

- The chart writes the hosts into an annotation of the Namespace. The policy reads it from
  `namespaceObject`, so one policy serves each tenant and needs no parameter object. The AppProject of a
  service admits no Namespace, so the service cannot change its own list.
- The policy fails closed: a tenant namespace without the annotation permits no host.
- The binding is part of the component. Its selector is the label that the chart gives each namespace, so
  the consumer has no value to set and cannot forget the binding.
- The policy also reads `GRPCRoute`. The AppProject does not admit this kind, but an admin can add it with
  `extraKinds`, and its method match also gives a path.

## Rejected alternatives

- A boolean `publicRoutes`: it gives the tenant each host of the Gateway.
- A policy and a binding for each tenant from the chart: the AppProject `services-admin` would need two more
  cluster-scoped kinds, and it admits only Namespace.
- The policy in the component `public-admission-policies`: the render of each present consumer would change,
  and the bindings of that component come from the consumer.
- One listener with a `hostname` for each service on the Gateway: the shared base would then hold the hosts
  of its services.
