# Proposal: #579

## Why

The listener of the runner scale set asks for 64Mi with a limit of 256Mi, far over its use (#579). A consumer
cannot override the values, because Helm replaces the list of containers.

## What Changes

The listener container has a memory request of 52Mi and a limit of 148Mi.

## Capabilities

Adds `runner-scale-set-values`.

## Impact

The listener pod of a consumer restarts with the new sizes. The change fits one pull request.

## Feasibility

Prometheus on 2026-12-21: the 7-day maximum of `container_memory_working_set_bytes` of the listener is
38.3 MiB, and of `container_memory_rss` 15.3 MiB.

## Existing Tool Considered

The values of the upstream chart `gha-runner-scale-set`. No code is built and none is deleted.
