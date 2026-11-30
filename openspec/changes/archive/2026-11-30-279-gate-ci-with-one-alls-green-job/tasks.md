# Tasks

## 1. The gate job

Kind: other.

- [x] 1.1 Add the job `gate` (check `CI gate`) to `.github/workflows/ci.yml` and replace the Bash `case` of the job `k8s` with re-actors/alls-green
  - Verification: `mise exec -- actionlint` and `.venv/bin/zizmor --offline .github/` exit 0 with no finding
- [x] 1.2 Check the decision of both jobs with the source of re-actors/alls-green at the pinned commit
  - Verification: with `GITHUB_OUTPUT` and `GITHUB_STEP_SUMMARY` set to scratch files and `src/` on the module path, `python -m normalize_needed_jobs_status '[]' '<allowed-skips of the job>' '<needs as JSON>'` exits 0 for results that are success or allowed skips, and 1 for a failed or cancelled job and for a skipped `private-data`

## 2. Deletions

Kind: other.

- [x] 2.1 Delete `tests/test-ci-check-names.sh`, its step, its path filter and the install of `yq` in the job `actions`
  - Verification: `git grep -n test-ci-check-names -- . ':!openspec' ':!CHANGELOG.md'` prints nothing
- [x] 2.2 Delete the change folder `openspec/changes/199-start-the-title-check-only-when`
  - Verification: `git ls-files openspec/changes/199-start-the-title-check-only-when` prints nothing

## 3. The required checks and the documents

Kind: other.

- [x] 3.1 Declare the required checks `CI gate` and `PR title / Semantic PR title` in `github/repository.yaml`
  - Verification: a JSON Schema validator accepts the file with `templates/github-repository.schema.json` of dan-petty/github-workflows
- [x] 3.2 Describe the gate in README.md, "Checks", and drop the deleted test from its table
  - Verification: `.venv/bin/yamllint --strict .` exits 0, and the section names the same needed jobs and required checks as `ci.yml` and `github/repository.yaml`

## Live checks

- On a pull request, a commit that `yamllint --strict` refuses makes `YAML` and `CI gate` fail.
- A manual run of `ci.yml` on the branch, or a pull request that changes documents only, passes `CI gate` with a skipped job.

## Pending a person

- Pending a person: after the merge, give each open pull request a new head and confirm its check `CI gate`. Then set the required checks of the live ruleset `main` to `CI gate` and `PR title / Semantic PR title`.
