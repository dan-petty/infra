# Proposal: #647

## Why

The chart `service-tenant` has no key that lets a namespace attach a route to the Gateway `public`
(#647). The label `public-ingress-routes` alone admits a route for each host, also for the host of
another service.

## What Changes

- A namespace of the services entry gets the optional key `publicRoutes.hostnames`. The chart writes the
  label and the annotation `public-ingress-hostnames` from it.
- The component `tenant-public-route-hosts` holds an admission policy and its `Deny` binding. A tenant can
  attach a public route only for the hosts of the annotation.

## Capabilities

Modifies `service-repos` and `k8s-public-ingress-plane`.

## Impact

An entry without `publicRoutes` gets the same render. No present base or component changes its render,
because the policy is in a component of its own. The change fits one pull request.

## Feasibility

A local kube-apiserver v1.37.0 with the CRDs of the base `gateway-api-crds` accepts the
policy. Its server-side dry run admits a route for a listed host. It refuses another host, no
host, a wildcard, and a route of a tenant namespace without the key.

## Existing Tool Considered

`ValidatingAdmissionPolicy` of Kubernetes covers the need, and the repository already uses it. No
controller and no code is built. The Gateway API has no field that limits the hosts of one namespace on
a shared listener. The change deletes no code.
