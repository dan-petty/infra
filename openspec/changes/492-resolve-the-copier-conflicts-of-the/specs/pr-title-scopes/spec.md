## MODIFIED Requirements

### Requirement: infra declares the scopes of its own titles
`.copier-answers.yml` of infra SHALL hold the answer `scopes` with the 10 scopes of an infra pull request title other than `ci`, `deps`, `docs`, `main` and `spec`. `.github/labels.yml` SHALL hold a `scope/<name>` label for those 10 names, `ci`, `deps` and `docs`, and `.github/workflows/pr-title.yml` SHALL pass in the input `scopes` of `pr-title.yml` of dan-petty/github-workflows those 13 names, `main` and `spec`, each once and one on each line.

#### Scenario: The scopes of the issue titles
- **WHEN** `diff <({ yq '.[].name | select(test("^scope/")) | sub("^scope/"; "")' .github/labels.yml; printf '%s\n' ci deps docs main spec; } | LC_ALL=C sort -u) <(yq '.jobs."pr-title".with.scopes | trim' .github/workflows/pr-title.yml | LC_ALL=C sort)` runs in Bash in infra
- **THEN** it exits 0 and prints nothing, so the input holds `security`, `terraform`, `templates` and `tools` with each other scope

#### Scenario: A title with a scope of the list
- **WHEN** the title of a pull request into `main` of infra gives the scope `deps`
- **THEN** the live check `GET /repos/dan-petty/infra/commits/<sha>/check-runs` of its head commit gives `PR title / Semantic PR title` with the conclusion `success`

#### Scenario: A title with another scope
- **WHEN** the title of that pull request changes to give a scope that `.github/workflows/pr-title.yml` does not list
- **THEN** the live check of the same check runs gives a new `PR title / Semantic PR title` with the conclusion `failure`
