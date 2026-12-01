# Tasks

## 1. The preset keeps the Renovate defaults

Kind: other.

- [x] 1.1 Remove `rebaseWhen` and `updateNotScheduled` from `renovate/base.json`, and state the behavior in `renovate/README.md`
  - Verification: `$ mise exec -- tests/test-renovate-presets.sh` exits 0
  - Verification: `$ jq -e 'has("rebaseWhen") or has("updateNotScheduled") | not' renovate/base.json` exits 0

## Workflow follow-up

- Pending a person or an agent: after the merge, see Renovate rebase a red pull request that is behind `main`, and see its checks run again (Renovate log, or the commit date of the branch).
