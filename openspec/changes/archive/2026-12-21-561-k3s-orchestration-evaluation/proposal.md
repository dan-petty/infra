# Proposal: #561

## Why

The collection `k3s.orchestration` 1.3.0 can install k3s. #561 asks for a comparison with the roles of this
repository and a recorded decision.

## What Changes

A record in `docs/adr/` with the comparison table, the decision not to adopt the collection now, and the
cost estimate. No behavior changes, so the change has no spec delta.

## Capabilities

None.

## Impact

No consumer sees a change. The change fits one pull request.

## Feasibility

The collection was read from a clone of tag 1.3.0. `ansible-playbook` on the devtools image finds no
filter `ansible.utils.ipwrap`, and `python3 -c "import netaddr"` fails.

## Existing Tool Considered

`k3s.orchestration` 1.3.0 is the tool that the record evaluates. No code is built and none is deleted.
