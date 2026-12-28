# Proposal: dan-petty/github-workflows#345

## Why

The template of dan-petty/github-workflows renders no `github/repository.yaml` any more, and its update deleted the file here (dan-petty/github-workflows#345). The text of this repository still names the file as the source of the ruleset `main`.

## What Changes

- The requirement of `ci-check-names` on the required checks names the OpenTofu root that holds the ruleset `main`.
- `README.md`, `.github/workflows/ci.yml`, `tf/modules/github-repository/README.md` and `tf/modules/github-repository/variables.tf` name the merge settings, the root or the defaults of the module.
- `openspec/changes/175-hold-the-pages-and-collaborator-settings/` is gone. Its issue #175 is closed as not planned, and it plans fields of the deleted file.
- `.copier-answers.yml` holds the answer `pages_workflow: true`, so the template renders `.github/workflows/pages.yml` and its update moves the pin. Renovate does not move this pin any more (dan-petty/github-workflows#344).
- No setting on GitHub changes. The change fits one pull request.

## Capabilities

### Modified Capabilities

- `ci-check-names`: the source of the ruleset `main`.

## Impact

- A reader finds the place where a setting of this repository changes.

## Feasibility

- `devops repos onboard` of devops-cli 0.430.0 reads no settings file: `git grep 'github/repository\.ya\?ml' v0.430.0 -- src` in dan-petty/devops-cli prints nothing.
- `devops gh api repos/dan-petty/infra/rulesets` names the ruleset `main`, and the entry `infra` of the root lists `CI gate` and `PR title / Semantic PR title` in `required_checks`.

## Existing Tool Considered

OpenTofu with the GitHub provider holds the settings already. This change builds no code.
