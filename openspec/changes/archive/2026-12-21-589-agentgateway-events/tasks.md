# Tasks

## 1. Controller events

Kind: behavior.

- [x] 1.1 Add the failing cases to the agentgateway base test
  - Verification: `$ tests/test-agentgateway-bases.sh`
- [x] 1.2 Add the base, its test root and its CI entry
  - Verification: `$ tests/test-agentgateway-bases.sh`

## 2. Documents

Kind: documents.

- [x] 2.1 Describe the base and name it in the values template
  - Verification: `$ grep -rn "agentgateway-controller" k8s/bases helm/agentgateway`

## Workflow follow-up

- homelab includes the base at the release tag (dan-petty/homelab#1917).
