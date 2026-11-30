# pr-title-scopes Specification

## Purpose

The scopes that the pull request title check of the reusable workflow `pr-title.yml` of dan-petty/github-workflows accepts in infra.

## Requirements

### Requirement: infra declares the scopes of its own titles
`.github/labels.yml` of infra SHALL declare a `scope/<name>` label for each scope of an infra pull request title other than `ci`, `deps`, `docs`, `main` and `spec`. `.github/workflows/pr-title-caller.yml` SHALL pass in the input `scopes` of `pr-title.yml` of dan-petty/github-workflows the name after `scope/` of each `scope/*` label and those five scopes, each once and one on each line.

#### Scenario: The scopes of the issue titles
- **WHEN** `diff <({ mise exec -- yq '.[].name | select(test("^scope/")) | sub("^scope/"; "")' .github/labels.yml; printf '%s\n' ci deps docs main spec; } | LC_ALL=C sort -u) <(mise exec -- yq '.jobs."pr-title".with.scopes | trim' .github/workflows/pr-title-caller.yml | LC_ALL=C sort)` runs in Bash in infra
- **THEN** it exits 0 and prints nothing, so the input holds `security`, `terraform`, `templates` and `tools` with each other scope

#### Scenario: A title with a scope of the list
- **WHEN** the title of a pull request into `main` of infra gives the scope `deps`
- **THEN** the live check `GET /repos/dan-petty/infra/commits/<sha>/check-runs` of its head commit gives `PR title / Semantic PR title` with the conclusion `success`

#### Scenario: A title with another scope
- **WHEN** the title of that pull request changes to give a scope that `pr-title-caller.yml` does not list
- **THEN** the live check of the same check runs gives a new `PR title / Semantic PR title` with the conclusion `failure`
