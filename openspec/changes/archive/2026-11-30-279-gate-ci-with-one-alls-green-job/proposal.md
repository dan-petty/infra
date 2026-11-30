# Proposal: gate CI with one alls-green job

## Why
#279 is the infra half of dan-petty/github-workflows#8. The job `K8s` of `ci.yml` decides its result with a Bash `case`, and `tests/test-ci-check-names.sh` runs that script and reads the workflow. The ruleset `main` requires each check job by name, so a person must edit the ruleset for each new or renamed check job, and `github/repository.yaml` declares no required check.

## What Changes
- A job `gate`, with the check name `CI gate`, needs the job `changes` and each check job. re-actors/alls-green v1.3.0, pinned by commit SHA, decides its result. A needed job that has a condition can be skipped. The job `private-data` has no condition and must succeed.
- The job `k8s`, with the check name `K8s`, uses the same action in place of its Bash `case`.
- `tests/test-ci-check-names.sh` leaves, with its step in the job `actions`, its path filter, and the install of `yq` in that job, which only the test used.
- In `github/repository.yaml`, the ruleset `main` requires the checks `CI gate` and `PR title / Semantic PR title` of GitHub Actions.
- The change folder `openspec/changes/199-start-the-title-check-only-when` leaves. It belongs to #199, which is closed as not planned, and its tasks run the deleted test.
- README.md, "Checks" and the comments of `ci.yml` describe the gate.
- No test reads the workflow. `actionlint`, `zizmor` and a live run are the proof.
- The change fits one pull request.

## Capabilities
- `ci-check-names` (modified): a new requirement for the check `CI gate` and the declared required checks. A requirement for the check `K8s` takes the place of the requirement of the conditional reusable workflow call, whose last scenario ran the deleted test.

## Impact
- The change renames no job and removes no job, so each check that the live ruleset `main` requires still reports.
- Pending a person: the live ruleset changes only by hand. After the merge, each open pull request needs a new head, so that it reports `CI gate`. Then a person sets the required checks of the ruleset.
- The checks `Analyze (actions)` and `CodeQL` are no declared required check. The rule `code_scanning` of the ruleset blocks a merge when CodeQL finds an alert of the severities of the rule, while its analysis runs, and when CodeQL is not configured.

## Feasibility
Confirmed on 2026-11-30:
- `gh api repos/dan-petty/infra/rulesets/27802057` gives 13 required checks: `Analyze (actions)`, `Ansible`, `Changes`, `CodeQL`, `K8s`, `K8s templates`, `OpenTofu`, `PR title / Semantic PR title`, `Private-data guard`, `Renovate presets`, `YAML`, `actionlint` and `shellcheck`. The check runs of `ci.yml` on commit `e20dfb5` come from the app 15368, GitHub Actions.
- The annotated tag `v1.3.0` of re-actors/alls-green has a verified signature and names commit `b5b5b37504aa4183270bd3d855c52a67f212be35`. The repository is not archived and has the license BSD-3-Clause. Its `action.yml` is a composite action that runs `python -m normalize_needed_jobs_status` with the Python standard library only. The runner image Ubuntu 26.04 (20261122.9.1) holds `python-is-python3`. The Actions permissions of infra allow all actions.
- The source of that commit, run with the `with` values of `ci.yml`, passes `CI gate` when each needed job succeeds, when each job with a condition is skipped, and when only `changes` is skipped. It fails the gate for a failure of each needed job, for a cancelled job, for a failed or cancelled `changes`, and for a skipped `private-data`. For the job `k8s`, it gives the exit code of the Bash script for each of the seven result pairs of the deleted test.
- `mise exec -- actionlint` (1.7.12) and `.venv/bin/zizmor --offline .github/` (1.33.1) report no finding.
- `github/repository.yaml` passes `templates/github-repository.schema.json` of dan-petty/github-workflows `v0.2.0`.
- The documentation of GitHub, "Code scanning merge protection", gives the three cases of the rule `code_scanning` in "Impact".
- The README of dorny/paths-filter at the pinned commit says that, for a pull request, the action reads the modified files from the GitHub REST API against the base branch. So a pull request that changes `ci.yml` runs each job.

## Existing Tool Considered
re-actors/alls-green (https://github.com/re-actors/alls-green, BSD-3-Clause, v1.3.0 of 2026-08-22) covers the need: it fails when a needed job failed or was cancelled, and it accepts only the skips that the caller names. This change builds nothing. It deletes the Bash `case` of the job `k8s` and `tests/test-ci-check-names.sh` (66 lines).
