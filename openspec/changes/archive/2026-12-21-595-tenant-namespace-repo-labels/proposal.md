# Proposal: #595

## Why

The chart `service-tenant` sets no `roadmap.devops-cli/owner` or `roadmap.devops-cli/repo` label on the
namespaces that it makes (#595). A project review of devops-cli finds the namespaces of a repository by
these labels, so the review of a service repository finds none.

## What Changes

Each namespace of a services entry and the store namespace get the two labels from `repoURL`.

## Capabilities

Modifies `service-repos`.

## Impact

The next sync of each tenant adds two labels. No values key changes. The change fits one pull request.

## Feasibility

`kubectl get namespaces --show-labels` on 2026-12-21 shows no repository label on the three tenant
namespaces of the one service. `kube_namespace_labels` exports the labels that a namespace has.

## Existing Tool Considered

Helm templates. No code is built and none is deleted.
