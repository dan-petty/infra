# Proposal: #368

## Why
Pull request #353 removed tests that only pin a value to a literal. An independent check of that pull request found nine deletions that also protected logic. The restore commit came after #353 merged, so main had no test for that logic.

## What Changes
Restore each lost check as a relation or behavior test. Each test compares a value to its source, or runs the code, and does not compare it to a literal. After this change `tests/test-ansible-collection.sh` has 39 cases, `tests/test-renovate-presets.sh` has 7 and `tests/test-service-repos.sh` has 54. The counts that change 350 gave for these files are no longer true.

- gvisor: a k3s server is refused unless `gvisor_allow_server` is set. `gvisor_api_host` and `gvisor_node_name` come from the inventory.
- nvidia: the opt-in gates of `nvidia_driver_branch` and `nvidia_gpu_power_limit` (new file `ansible/tests/nvidia_opt_in_gates.yml`).
- renovate base preset: the rules of docker-datasource tools come after the "container images" group rule.
- service-repos: the `images` guard, `ignoreApplicationDifferences`, the ImageUpdater selector, the service-tenants generator and the values source.

## Capabilities
No capability changes. The change adds tests and corrects two test descriptions (`renovate/README.md`, `docs/service-repos.md`).

## Impact
CI runs more cases. No product code changes.

## Feasibility
A mutation of the source made each new test fail, and the real source made it pass. The three suites pass: 39 of 39, 7 of 7 and 54 of 54. `helm unittest` is not run locally; CI runs it.

## Existing Tool Considered
The tests use `ansible-playbook`, `jq`, `yq` and `helm template`, which the repository already uses. No tool is built.
