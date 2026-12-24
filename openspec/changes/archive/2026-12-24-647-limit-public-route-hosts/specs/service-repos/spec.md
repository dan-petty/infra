## ADDED Requirements

### Requirement: A tenant namespace names its public hosts
The chart `service-tenant` SHALL give a Namespace the label `public-ingress-routes: "true"` and the annotation `public-ingress-hostnames` only when its entry sets `publicRoutes.hostnames`. The annotation SHALL hold the hosts of the list, separated by commas. The schema MUST refuse an empty list and a host with a wildcard.

#### Scenario: A namespace with public hosts
- **WHEN** `untt charts/service-tenant` renders an entry with `publicRoutes.hostnames` on one of two namespaces
- **THEN** only that Namespace has the label and the annotation

#### Scenario: A list that gives no exact host
- **WHEN** `untt charts/service-tenant` renders an entry with an empty list or with the host `*.example.com`
- **THEN** the render fails
