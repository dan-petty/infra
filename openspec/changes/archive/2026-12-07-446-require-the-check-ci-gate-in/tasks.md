# Tasks

## 1. Delete the field `required_checks` from the entry `dreamscaper`

Kind: data. Reads: `tf/github/dan-petty/repositories.yaml`, `tf/modules/github-repository/variables.tf`, `tf/github/dan-petty/main.tf`. Changes: `tf/github/dan-petty/repositories.yaml`.

- [x] 1.1 In `tf/github/dan-petty/repositories.yaml`, delete the two lines `required_checks:` and `- PR title / Semantic PR title` (lines 40 and 41) of the entry `dreamscaper`, so that the module default `["CI gate", "PR title / Semantic PR title"]` of `tf/modules/github-repository/variables.tf:63` with the integration 15368 of line 64 applies. The entry keeps `description`, `visibility`, `has_projects`, `has_wiki`, `ruleset_allowed_merge_methods` and `ruleset_id`. Change no other line, no other entry and no module file.
  - Verification: `$ git diff -U0 origin/main -- tf/github/dan-petty/repositories.yaml | grep -E '^[+-][^+-]'` prints the two deleted lines and no other line.
- [x] 1.2 Check that the change holds one file.
  - Verification: `$ git diff --name-only origin/main -- tf/` prints `tf/github/dan-petty/repositories.yaml` only.

## 2. Correct step 4 of the converge in the README

Kind: docs. Reads: `src/devops_cli/tf/converge.py` of devops-cli, `tf/github/dan-petty/README.md`. Changes: `tf/github/dan-petty/README.md`.

- [x] 2.1 In `tf/github/dan-petty/README.md`, replace the rule of the counts check in step 4 of the sequence of `devops tf converge` with the rule of the command: it stops on a destroy, a replace, or a create or update of a resource type outside `github_repository`, `github_repository_ruleset` and `github_repository_vulnerability_alerts`.
  - Verification: `$ git grep -n "removal of an empty rule" -- tf/github/dan-petty/README.md` prints nothing.

## 3. Run the checks of the jobs that read the file

Kind: other. Reads: `README.md` ("Checks"), `.github/workflows/ci.yml`, `.yamllint.yaml`. Changes: none.

- [x] 3.1 Run the checks of the job Workflows on the changed file, and the private-data guard.
  - Verification: `$ yamllint --strict tf/github/dan-petty/repositories.yaml` exits 0.
  - Verification: `$ pre-commit run --files tf/github/dan-petty/repositories.yaml` exits 0.
  - Verification: `$ scripts/private-data-scan.sh dir .` exits 0.
- [x] 3.2 Run the check of the job Repository checks.
  - Verification: `$ tests/test-tf-github-root.sh` prints `Success! 7 passed, 0 failed.`
- [x] 3.3 Run the commands of the job OpenTofu for the root.
  - Verification: `$ tofu fmt -check -recursive tf/` exits 0.
  - Verification: `$ tflint --recursive --config "$PWD/.tflint.hcl"` exits 0.
  - Verification: `$ trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' tf/github/dan-petty` reports no finding.
  - Verification: `$ tofu -chdir=tf/github/dan-petty init -backend=false` exits 0.
  - Verification: `$ tofu -chdir=tf/github/dan-petty validate` exits 0.

## Workflow follow-up

- Pending an agent: before the merge, review the plan of the branch (README of the root, "Plan and apply"): run `devops tf plan tf/github/dan-petty` from the branch, with the kubeconfig of the cluster and a token of the owner. One retry, then stop and comment the evidence on #446. A second agent in a separate session posts one comment that compares the plan with the edit: the plan changes one resource, the ruleset `main` of `dan-petty/dreamscaper`, and adds none and destroys none.
- Pending a person: merge the pull request into `main` after its checks pass. A merge of a pull request outside dan-petty/homelab is a step that `SECURITY.md` of dan-petty/devops-cli leaves to a person.
- Pending an agent: after the merge, check that each open pull request of dan-petty/dreamscaper reports `CI gate` with `devops gh pr list -R dan-petty/dreamscaper --json number,statusCheckRollup`, then run `devops tf converge tf/github/dan-petty --dry-run`, then `devops tf converge tf/github/dan-petty`, then `devops tf drift tf/github/dan-petty`, then `devops gh api repos/dan-petty/dreamscaper/rulesets/28085013`, and post the plan counts on dan-petty/dreamscaper#40. One retry, then stop and comment the evidence. A second agent in a separate session posts one comment on dan-petty/dreamscaper#40 that compares the result with the acceptance criteria: the counts of the converge (`0 to add, 1 to change, 0 to destroy`), the exit 0 of the drift check, and the contexts `CI gate` and `PR title / Semantic PR title` of the rule `required_status_checks`, each with integration 15368.
- The rule `code_quality` stays in the ruleset `quality` (ADR 0041 section 3 of dan-petty/devops-cli), and dan-petty/devops-cli#7497 deletes the onboard check that reports it as missing from `main`. This change changes neither the rule nor that check.
