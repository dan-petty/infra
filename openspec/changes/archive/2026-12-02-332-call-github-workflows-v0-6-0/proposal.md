# Proposal: call github-workflows v0.6.0 and drop mise and uv

## Why

#332: six jobs of `.github/workflows/ci.yml` install tools with `jdx/mise-action`, `mise install` and `uv sync`. The job `changes` uses `dorny/paths-filter` and the job `gate` uses `re-actors/alls-green`. The owner rules say that an external action lives in dan-petty/github-workflows, that a workflow installs no package, and that only the devtools repository keeps `mise.toml` and `mise.lock`. The release v0.6.0 of dan-petty/github-workflows runs each called job in the devtools image and has a workflow for each of these jobs.

## What Changes

- `ci.yml` calls `changes.yml`, `private-data.yml`, `k8s-validate.yml`, `opentofu.yml`, `ansible.yml` and `lint.yml` at the commit of v0.6.0. `pr-title-caller.yml` and `release-caller.yml` use the same commit.
- The tests of the service-repos base and the base browser, the private-data rules and the Renovate presets run as the job `Repository checks` of `k8s-validate.yml`.
- The job `YAML` goes: `lint.yml` runs yamllint with `.yamllint.yaml`.
- The job `CI gate` reads `toJSON(needs)` in a shell step: it fails when a job failed or was cancelled, and a skipped job passes.
- Delete `mise.toml`, `mise.lock`, `pyproject.toml` and `uv.lock`, the Renovate rules that read the npm pin of `tests/test-renovate-presets.sh`, and each text that names `mise exec`, `mise install` or `uv sync`.
- Delete `.github/actionlint.yaml`: the actionlint of the devtools image knows the runner label ubuntu-26.04.
- Delete `tests/test-trivyignore.sh`, the Renovate run, the config validator and the lookup of `tests/test-renovate-presets.sh`, and the consumer fixture `tests/renovate/` that only the Renovate run read.
- The specs `ci-check-names`, `renovate-copier`, `renovate-titles`, `renovate-schedule`, `pr-title-scopes` and `k8s-browser-base` lose each scenario that ran a deleted check or Renovate, and name their commands without `mise exec`. The change alters no behavior that a consumer of infra observes, so it has no spec delta and sets skip_specs: true. The OpenSpec archive refuses a delta that drops a scenario, so the same commit edits the specs.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

The checks `K8s templates`, `YAML`, `Renovate presets`, `OpenTofu`, `Ansible` and `Private-data guard` report under the names of the called workflows, for example `Ansible / Ansible`. Only `CI gate` and `PR title / Semantic PR title` are required, and `CI gate` keeps its name. The called `release.yml` asks the release App token for the permission `workflows: write`: the App must hold it. The strict validation of `renovate/base.json` and `renovate/k8s.json` no longer runs: `lint.yml` validates only `.github/renovate.json`. The Renovate extract and lookup of the pins no longer run.

## Feasibility

On 2026-12-02: the release v0.6.0 of dan-petty/github-workflows has the commit `0dbca72703cf99f62e6f1bc50d07ec8d7331ed14`. Its README and its workflows give the inputs used here (`filters`, `lint-directory`, `collection-directory`, `test-script`, `directory`, `examples`, `tflint-config`, `trivy-ignorefile`, `check-targets`, `timeout-minutes`). `scripts/opentofu-check.sh` of that commit runs the same four steps as the old job, with the same flags. The action `suzuki-shunsuke/github-action-renovate-config-validator` has the input `config_file_path`, but `lint.yml` passes none, so no workflow validates a preset file.

## Existing Tool Considered

The library workflows named above, in use. The change builds one shell step for the gate (7 lines, no package). The change deletes the internal test code listed in What Changes.
