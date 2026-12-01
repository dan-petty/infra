# Proposal: call the shared workflow lint and drop the job K8s

## Why
In #295, the jobs `actionlint` and `shellcheck` of `ci.yml` and the zizmor step of the job `YAML` repeat the reusable workflow `lint.yml` of dan-petty/github-workflows. The job `K8s` only reports the result of the job `k8s-validate`, which `CI gate` also reads, and the ruleset `main` requires no check `K8s`.

## What Changes
- A job `workflows`, with the check name `Workflows / Lint`, calls `lint.yml` at the commit of the release `v0.4.1`. It has no condition and grants `contents: read`.
- `CI gate` needs the job `workflows` and accepts no skip of it.
- The jobs `actions`, `shell` and `k8s`, the zizmor step of the job `yaml`, and the path filters `actions` and `shell` leave.
- The lint runs on each event of `ci.yml`, not only when a path filter matches. zizmor audits `.github/`, not only `.github/workflows/`.
- README.md and each document that names the job `K8s` describe the jobs of `ci.yml`.
- No test reads the workflow. `actionlint`, `zizmor` and a live run are the proof.
- The change fits one pull request. The cancel of the `push` runs on `main` is a separate bug (#296).

## Capabilities
- `ci-check-names` (modified): a new requirement for the check `Workflows / Lint`. The gate requirement also needs the shared lint to succeed. The requirement for the check `K8s` leaves.

## Impact
- The checks `K8s`, `actionlint` and `shellcheck` no longer report. The check `Workflows / Lint` is new. No ruleset names one of these checks as required, so no person changes a ruleset.
- The check `Workflows / Lint` takes its tool versions from the release that `ci.yml` pins. `mise.toml` and `uv.lock` still pin the tools of a local run, so the two can differ after an update.

## Feasibility
Confirmed on 2026-12-01:
- `gh api repos/dan-petty/infra/rules/branches/main` names one ruleset, 27802057. Its required checks are `Analyze (actions)`, `CI gate`, `CodeQL` and `PR title / Semantic PR title`.
- The tag `v0.4.1` of dan-petty/github-workflows names commit `1a71dc580274d51a94460f67d76e61a1c817f11f`, which the job `k8s-validate` pins. The newer release `v0.5.0` changes no `lint.yml`, `mise.toml` or `mise.lock` (compare `v0.4.1...v0.5.0`).
- `lint.yml` of that commit has `on: workflow_call` and one job `Lint` with `contents: read`. The job runs `actionlint`, `shellcheck` on each tracked `*.sh` file and `zizmor --offline .github/`, on `ubuntu-26.04` when the caller gives no runner.
- The section `lint.yml` of its README says that the calling job must grant `contents: read`, and gives the check name `Workflows / Lint`.
- `mise.toml` of that commit and of infra pin actionlint 1.7.12 and shellcheck 0.11.0. zizmor 1.33.1 is in `mise.toml` of that commit and in `uv.lock` of infra.
- The three commands of `lint.yml`, with the tools of the `mise.lock` of that commit, report no finding on the tree of this change. A scratch `*.sh` file with the finding SC2086 makes the shellcheck command exit non-zero.

## Existing Tool Considered
`lint.yml` of dan-petty/github-workflows (https://github.com/dan-petty/github-workflows#lintyml) covers the need. This change builds nothing. It deletes the jobs `actions`, `shell` and `k8s`, the zizmor step of the job `yaml` and two path filters.
