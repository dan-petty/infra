# Proposal: #350

## Why
Some tests of this repository compare a role default, a chart default or a field of a render to a literal (#350). They test no code logic. Each change of a value changes the test, and the checks of the tools (`kubeconform`, `renovate-config-validator`, `helm lint`) already find a wrong shape.

## What Changes
- Delete `ansible/tests/common_defaults.yml` and `ansible/tests/nvidia_defaults.yml`, which compare role defaults to literals.
- In `ansible/tests/gvisor_defaults.yml`, compare the node name and the API host with their sources, keep the apt suite of the version and the fallback of the API host, and run the role on the controller to check that the gate keeps a k3s server out unless a play sets `gvisor_allow_server`.
- Add `ansible/tests/nvidia_opt_in_gates.yml`: the gates of `nvidia_driver_branch` and `nvidia_gpu_power_limit` are complements or equal, and the role writes the legacy repository, the pin and the power limit service from the variable.
- Remove the case of the default requests and limits from `charts/service-tenant/tests/limitrange_test.yaml` and the case of the default host from `charts/example/tests/configmap_test.yaml`.
- Remove seven cases of `tests/test-renovate-presets.sh` that compare `automerge`, `rangeStrategy`, `abandonmentThreshold`, the reviewers, the copier schedule, `separateMinorPatch` and the tool groups to a value. Keep the six cases that check a relation between rules, and add one case for the order of the group rules.
- Replace 13 cases of `tests/test-service-repos.sh` that compare a field of the rendered overlay to a literal with cases that compare two sources: the folder and the prefix of the generators, the values source of the tenant, the optional keys and the guard of the `templatePatch`, the field that Image Updater writes, and the selector of the `ImageUpdater`. Keep the cases of a safety field.
- Change the scenarios of the requirements that named a removed test.

## Capabilities
- `renovate-copier`: modified.
- `renovate-schedule`: modified.
- `common-default-target`: modified.

## Impact
No product file changes. CI runs the same commands: the ansible test plays are found with a glob, and the shell tests keep their names. Renovate loses no rule, and the role loses no default.

## Feasibility
The premise was confirmed with the files: each removed case compares one setting to a literal. `tests/test-renovate-presets.sh 2` passed 13 of 13 cases and `tests/test-service-repos.sh 3` passed 51 of 51 cases before the change. The commands pass 7 of 7 and 54 of 54 after it. `tests/test-ansible-collection.sh` finds each test play with the glob `ansible/tests/*.yml`, so no deleted file leaves an orphan reference in `ci.yml`.

## Existing Tool Considered
No code is built. `renovate-config-validator` checks the shape of the presets, `kubeconform` checks the rendered manifests, and `helm lint` checks the charts. The change deletes internal test code.
