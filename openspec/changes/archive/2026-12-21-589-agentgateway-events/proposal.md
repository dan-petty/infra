# Proposal: #589

## Why

With `rbac.gatewayNamespaces` set, chart `agentgateway` 1.8.1 grants `events` only in those namespaces, so
the controller cannot record the Events of its leader election in its own namespace (#589).

## What Changes

New base `k8s/bases/agentgateway-controller` with a Role and a RoleBinding for `create` and `patch` of core
events in `agentgateway-system`.

## Capabilities

Modifies `k8s-agentgateway-bases`.

## Impact

A consumer adds the base to get the permission. No existing object changes. The change fits one pull request.

## Feasibility

Loki holds `events is forbidden` for the ServiceAccount at 2026-12-19T15:06:45Z, and `kubectl auth can-i
create events` says `no`. The chart 1.8.1 template and upstream `main` hold no events rule in the Role.

## Existing Tool Considered

Kustomize. The chart has no value that adds a rule. No code is built and none is deleted.
