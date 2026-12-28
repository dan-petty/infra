# ci-check-names Specification

## Purpose

The checks of `ci.yml` that a ruleset can require keep one name, whether their work runs or is skipped.

## Requirements

### Requirement: One gate check reports the result of every check job
The job `gate` of `.github/workflows/ci.yml` SHALL report `CI gate`, run with `if: always()` and need `changes` and each job that runs or calls a check. It SHALL fail when a needed job fails or is cancelled. It SHALL pass when each needed job succeeds or is skipped. The ruleset `main`, which the root `tf/github/dan-petty` of dan-petty/homelab holds, SHALL require `CI gate` and `PR title / Semantic PR title` of GitHub Actions.

#### Scenario: A change of documents only
- **WHEN** a pull request changes only `README.md`
- **THEN** the live run shows each check job with a path filter as skipped and the check `CI gate` as success

#### Scenario: A manual run
- **WHEN** a person starts `ci.yml` with `workflow_dispatch`
- **THEN** the live run shows each filter of the job `Changes` as true, each check job runs, and `CI gate` reports their result

#### Scenario: A check job fails
- **WHEN** a commit of a pull request holds a YAML file that `yamllint --strict` refuses
- **THEN** the live run shows the check `Workflows / Lint` and the check `CI gate` as failure

#### Scenario: A needed job that does not exist
- **WHEN** `actionlint` reads an entry of `needs` of `gate` that names no job
- **THEN** it exits non-zero

### Requirement: The shared lint checks the workflows and the shell scripts
The job `workflows` of `.github/workflows/ci.yml` SHALL call `lint.yml` of dan-petty/github-workflows at the commit of a release tag, with no condition, and grant it `contents: read`. The call SHALL report the check `Workflows / Lint`.

#### Scenario: A change of documents only
- **WHEN** a pull request changes only `README.md`
- **THEN** the live run shows the check `Workflows / Lint` as success

#### Scenario: A shell script with a finding
- **WHEN** a commit of a pull request holds a `*.sh` file that `shellcheck` refuses
- **THEN** the live run shows the check `Workflows / Lint` and the check `CI gate` as failure
