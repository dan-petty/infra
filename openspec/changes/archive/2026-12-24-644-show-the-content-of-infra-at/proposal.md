# Proposal: #644

## Why

The README of infra reads as an early stub (#644). The opening names no Kubernetes and no cloud. The text "The real templates so far are" leaves out most templates, and it names #14 to #19 as later items, but they are closed.

## What Changes

- The first paragraph of `README.md` says what infra is, for whom, and how a consumer uses it.
- The new section "What is in here" lists the templates of each area and one command that renders a base.
- The new section "Which templates are here" holds the ownership text of the old opening. It says that the live OpenTofu roots are in a private repository.
- The paragraph "The real templates so far are" goes away. The README of each folder names its templates and consumers.
- The lists in `k8s/bases/README.md` and `k8s/components/README.md` get their missing rows: `cloudflared-public`, `otel-ingest`, `public-admission-policies` and `public-service`.

The change is a document only, so it has no spec delta. It fits one pull request.

## Capabilities

None.

## Impact

`README.md`, `k8s/bases/README.md` and `k8s/components/README.md`. Each old heading keeps its text, so each link and each reference of `AGENTS.md` stays correct. No consumer must change a pin.

## Feasibility

- `helm/` holds 32 values templates, `tf/modules/` holds 5 modules and `ansible/roles/` holds 7 roles, without the `example` fixtures. The table names each of them.
- `kustomize build k8s/bases/valkey` renders 5 objects with no cluster.

## Existing Tool Considered

The change is prose. It adds no tool and deletes no code.
