# Proposal: give the person-only project steps to agents

## Why
#411. Some documents say that a person must do a project step: remove an old object after a migration, remove an exclusion of a check, set a release secret, change a repository setting, reboot a host, or run a check by hand. The owner decision of 2026-12-03 gives each such step to an agent when a command can do it, with a number, a limit and a review. The section "Agent Steps" of SECURITY.md in dan-petty/devops-cli holds the rule.

## What Changes
- Each in-scope statement names an agent, a command, a number or limit, a review and the action when the review fails. The files are `docs/service-repos.md`, `helm/README.md`, `ansible/roles/common/README.md`, `k8s/bases/valkey/README.md`, `renovate/README.md`, `renovate/base.json`, `github/repository.yaml`, the READMEs, `variables.tf`, `versions.tf` and the test comments under `tf/`, and the open changes 169, 175 and 239.
- `openspec/config.yaml` equals the template of dan-petty/github-workflows, except the first line of context. The agent wrote that line from README.md in 224 characters.
- The spec `tf-github-root` names the review of the plan before the merge and of the drift check after the run.
- The specs `service-repos`, `k8s-research-bases`, `k8s-browser-base`, `prometheus-rule-loader` and `common-default-target` name an agent as the actor of each live check, and the pause scenario names no actor.
- Stays with a person: the merge of a pull request, a secret value that an agent would see, a new key that needs the login of a person at GitHub, the revoke of the old key, the 14-day limit of an ignore entry and the owner decision after it, and work on hardware.

## Capabilities
- `tf-github-root` (modified): the README gives the review. Archive refuses a rename of a scenario, so the titles "The plan of a person ..." and "The README holds the steps of the owner" stay.
- `service-repos` (modified): the actor of four live checks; the pause names no actor.
- `k8s-research-bases`, `k8s-browser-base`, `prometheus-rule-loader`, `common-default-target` (modified): the actor of a live check.

## Impact
- No file under `k8s/`, `charts/` or `ansible/` changes a rendered value or a task. Only comments and documents change, so each CI job that reads them passes with the same result.
- The preset `renovate/base.json` changes one description string.

## Feasibility
Confirmed on 2026-12-03:
- The template of dan-petty/github-workflows on `main` (commit 8df6f562, #141) holds the rule "Pending a person" for hardware, a secret value, a login of a person at a provider and a merge, and `openspec/config.yaml` of infra differed from it in 3 places.
- `devops repos onboard --help` lists `--plan`, `--confirm`, `--only` and `--rotate-release-key`. Row 6 seals the key by reference (`settings_rows.py`, `release_secret_row`).
- `devops infra node --help` lists `reboot`. `devops tf converge` refuses no agent caller.
- The code gates stay: `devops tf apply` and `devops tf destroy` refuse an agent, and `devops tf converge` applies only the changes of ADR 0046.

## Existing Tool Considered
The commands `devops repos onboard`, `devops tf converge` and `devops infra node` cover each step. This change builds nothing and deletes no code.
The change fits one pull request.
