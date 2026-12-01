# renovate-rebase Specification

## Purpose

How the shared Renovate preset `renovate/base.json` keeps an open update pull request current, so that a fault outside the update does not stop it.

## Requirements

### Requirement: An update that is behind main gets new checks
`renovate/base.json` SHALL leave `rebaseWhen` and `updateNotScheduled` at the Renovate defaults, so that Renovate rebases an automerge pull request that is behind the base branch, also outside the schedule.

#### Scenario: A fault of main ends
- **WHEN** an update pull request failed its checks and `main` then receives a new commit
- **THEN** a later Renovate run rebases the branch and the checks run again, with no step of a person
