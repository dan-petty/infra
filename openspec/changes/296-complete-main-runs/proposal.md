# Proposal: complete each CI run of a push to main

## Why
`ci.yml` set the concurrency group `ci-${{ github.ref }}` with `cancel-in-progress: true` for each event (#296). So a push to `main` cancelled the CI run of the push before it. The job `changes` compares only the commits of its own push. So the next run skipped each lost check whose files its own push did not change, and `CI gate` could succeed on the newer commit.

## What Changes
- `.github/workflows/ci.yml` sets the group `${{ github.workflow }}-${{ github.event.pull_request.number || github.run_id }}` and `cancel-in-progress: ${{ github.event_name == 'pull_request' }}`. A comment gives the reason.
- A new run of a pull request cancels the older run of that pull request. Each push run and each manual run has a group of its own.
- The change has no spec delta and sets `skip_specs: true`: it changes only a CI workflow, which no consumer of infra runs (`openspec/config.yaml`).
- No test reads the workflow. `actionlint`, `zizmor` and the live runs are the proof.

## Capabilities
None.

## Impact
- Each check keeps its name, so the ruleset `main` and its required checks stay as they are.
- Pushes to `main` that come close together run at the same time. No job of `ci.yml` or of a workflow that it calls gets a write permission or keeps a cache, so two runs share nothing that they write.
- `main` can use more runner time, because no push run stops early.
- No template, input or called workflow changes, so no consumer of infra changes. The type `ci` makes no release (README.md, "Releases").
- A standard form for the CI workflow of each other repository is a separate item (dan-petty/github-workflows#58).
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-01:
- `.github/workflows/ci.yml` of `main` at ed3983c sets the group and the cancel that Why names.
- `GET /repos/dan-petty/infra/actions/workflows/ci.yml/runs?event=push&branch=main`: 67 of the 200 newest runs have the conclusion `cancelled`.
- Run 46527384972 (ca7237f, which changed `ci.yml`): the jobs `Ansible`, `OpenTofu` and `K8s run / Validate` are `cancelled`. The annotation of `Ansible` says "Canceling since a higher priority waiting request for ci-refs/heads/main exists".
- Run 46527534388 (bf76c63, the next push, which changed only a Helm chart): the job `Changes` ran `git diff` from ca7237f to `main` and set the filters `tofu`, `ansible` and `renovate` to `false`. `Ansible`, `OpenTofu` and `Renovate presets` were `skipped`, and `CI gate` succeeded. So neither of these two runs on `main` completed `Ansible` or `OpenTofu`.
- A push run compares its own push also when `main` has a newer commit. actions/checkout fetches the commit of the run into `refs/remotes/origin/main` (log of job 142231915671), and dorny/paths-filter at its pinned commit ceb8a2b compares the `before` commit of the push with that ref (`src/main.ts`, `src/git.ts`).
- [GitHub docs](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-workflow-concurrency): by default a new run of a group cancels a pending run of the group, also with `cancel-in-progress: false`. `cancel-in-progress: true` cancels the run in progress too. Both keys take an expression of the context `github`.
- GitHub docs, "Contexts reference" and "Evaluate expressions": a property that does not exist gives an empty string, which is falsy, and `github.run_id` is unique for each run. So the group holds the number of the pull request for the event `pull_request`, and the run ID for the events `push` and `workflow_dispatch`, which are the other events of `ci.yml`.

## Existing Tool Considered
The `concurrency` key of GitHub Actions covers the need. The change builds nothing and deletes no code. It changes the two values of that key.
