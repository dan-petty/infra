# Proposal

## Why

Issue #199 asks that a push to a pull request and an edit that changes only its body start no billed job of the title check, because in a private repository each start of a runner costs one GitHub Actions minute. This repository holds the caller of the reusable title workflow, so the edit half of the rule lands in `.github/workflows/pr-title-caller.yml` and in `README.md`. Commit f1067fd moved the reusable workflow and the Copier template to dan-petty/github-workflows, so the push half and the `copier update` half stay with that repository, and this plan adds no code here that compensates for them.

## What Changes

- Add the job condition `if: github.event.action != 'edited' || github.event.changes.title != null` to the job `pr-title` of `.github/workflows/pr-title-caller.yml`, so an edit that leaves the title unchanged starts no job and uses no billed minute.
- Keep the event types `opened`, `edited`, `synchronize` and `reopened` and the pin of `.github/workflows/pr-title-caller.yml`, because a push moves the head commit and a skipped caller job reports only `PR title`, so the new commit would carry no result for the required check `PR title / Semantic PR title`.
- Keep the push skip, the boolean input `validate-single-commit` and the Copier template in dan-petty/github-workflows: the probe line reports that the reusable title workflow is no file at the root of the staging commit, and that commit f1067fd deleted or renamed it.
- Add one paragraph to `README.md` after the caller table of `## Call the reusable workflows` that names the events which start the check, the reason a body-only edit starts no job, and the README of dan-petty/github-workflows that holds the called job and its inputs.
- Carry no spec delta: the change edits a workflow and a document only, it adds no Python code that an offline test can assert, and the requirement of `pr-title-scopes` stays true because the caller keeps its pin.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- Code: `.github/workflows/pr-title-caller.yml`
- Documents: `README.md`

## Feasibility

- The probe line says, word for word: "The path `.github/workflows/pr-title.yml` is no file at the root of the staging commit. These files of the commit are candidates: `tests/renovate/.github/workflows/pr-title.yml`. Commit f1067fd 2026-11-27 feat: call the workflows of github-workflows (#235) deleted or renamed it."
- The probe line says, word for word: "The path `tests/test-repository-template.sh` is no file of the staging commit."
- The `list_files` call on the root this run returned 31 entries with no `templates` folder and no `copier.yml`, and the `list_files` call on `.github/workflows` returned `ci.yml`, `pr-title-caller.yml` and `release-caller.yml`, so this repository holds neither the reusable title workflow nor the Copier template.
- The `read_file` call on `.github/workflows/pr-title-caller.yml` this run returned 22 lines: `.github/workflows/pr-title-caller.yml:10:types: [opened, edited, synchronize, reopened]`, `.github/workflows/pr-title-caller.yml:18:name: PR title` and `.github/workflows/pr-title-caller.yml:19:uses: dan-petty/github-workflows/.github/workflows/pr-title.yml@7b87b8c4e7a638fa1f3cd69903e720fdd487728a # v0.2.0`, and the job holds no `if:` key and no `with:` key, so the caller starts on all four events and passes no input.
- The `read_file` call on `tests/test-ci-check-names.sh` gives `tests/test-ci-check-names.sh:10:workflow="$root/.github/workflows/ci.yml"`, so the test reads the caller jobs of `ci.yml` only, and gives `tests/test-ci-check-names.sh:3:a reusable workflow "<job> / <called job>" when it runs, and "<job>" when it is skipped`, which is why this change skips the caller job only on an event that creates no commit.
- The `read_file` call on `README.md` lines 125 to 145 gives `README.md:130:infra calls the reusable workflows of`, `README.md:133:gives the inputs, the outputs and the permissions of each workflow.` and `README.md:138:PR title / Semantic PR title`, so the inputs of the reusable workflow are documented in dan-petty/github-workflows and the row of this caller is in the caller table of this README.
- The `read_file` call on `README.md` lines 176 to 192 gives `README.md:181:.venv/bin/zizmor --offline .github/workflows/` and `README.md:182:mise exec -- actionlint`, which are the two checks that the workflow files of this change must pass.
- The `read_file` call on `github/repository.yaml` gives `github/repository.yaml:13:squash_merge_commit_title: PR_TITLE`, `github/repository.yaml:71:# The command adds each check that reported on the template pull request` and `github/repository.yaml:76:required_status_checks: []`, so the squash commit of this repository takes the pull request title and the onboarding command adds the required checks.
- The `read_file` call on `.github/workflows/ci.yml` lines 145 to 215 gives `.github/workflows/ci.yml:207:if: always()` on the gate job `K8s` and `.github/workflows/ci.yml:149:when it runs, and "K8s run" when it is skipped, so a ruleset requires the job k8s below, not this`, so a gate that always reports one name needs a runner of its own, which is the minute this change saves.
- The `references` call for `validate-single-commit` answered "No line of the commit holds 'validate-single-commit'.", so no file of this commit declares that input and the caller cannot pass it to the pinned release.
- The `references` call for `pr-title-caller` answered 8 files and 11 lines, with `README.md` at lines 32, 68, 90 and 138 and `openspec/specs/pr-title-scopes/spec.md` at line 13; the README rows change and the spec requirement stays true, and the other six files sit under `openspec/changes/archive/`.
- The `read_file` call on `openspec/specs/pr-title-scopes/spec.md` gives `openspec/specs/pr-title-scopes/spec.md:13:scripts/pr-title-scopes.sh .github/labels.yml`, and the `read_spec` call gives the purpose `The scopes that the pull request title check of the reusable workflow pr-title.yml of dan-petty/github-workflows accepts in infra.`, so the check keeps its scopes because the pin stays.
- The `read_file` call on `openspec/changes/archive/2026-11-27-234-use-github-workflows/proposal.md` gives `openspec/changes/archive/2026-11-27-234-use-github-workflows/proposal.md:9:Delete the moved files from infra: the reusable workflows` and `openspec/changes/archive/2026-11-27-234-use-github-workflows/proposal.md:10:infra holds no render of the template`, which is the archive of the move of the reusable workflow and the Copier template to dan-petty/github-workflows.
- The `read_file` call on `openspec/changes/archive/2026-11-26-179-the-required-check-k8s-never-reports/design.md` gives `openspec/changes/archive/2026-11-26-179-the-required-check-k8s-never-reports/design.md:4:because GitHub counts a skipped required check as passed.`, which is the record of this repository that a skipped required check blocks no merge.
- The `read_file` call on `tests/renovate/.github/workflows/pr-title.yml` gives `tests/renovate/.github/workflows/pr-title.yml:3:GitHub runs only the workflows of the root .github/workflows/, so this file never` and `# v0.1.0` on line 18, so the fixture is a render of the template of dan-petty/github-workflows that never runs.
- The `find_issues` call for `pr-title title check` listed #199, #198, #239, #206, #169, #174 and #175; the `read_issue` call on #198 shows the comment of dan-petty that the reusable title workflow no longer exists in `dan-petty/infra` and that `.github/workflows/pr-title-caller.yml` sets no `concurrency` key, and the `read_issue` call on #206 shows a deferred item about the `runs-on` input of the reusable workflows, so neither shares a path with this change.
- The review finding on criterion 1 is no defect: the criterion names a job of the reusable workflow, which is no file of this commit, and a skip of the caller job of `.github/workflows/pr-title-caller.yml` on `synchronize` would report only `PR title` (`tests/test-ci-check-names.sh:3:a reusable workflow "<job> / <called job>" when it runs, and "<job>" when it is skipped`), so the new head commit of a push would carry no result for the required check `README.md:138:PR title / Semantic PR title`; the criterion stays `pending-person` because only a change in dan-petty/github-workflows delivers it, and the owner closed plan pull request #245 of #198 for the same reason.
- The review finding on the `copier update` criterion is no defect: the `list_files` call on the root returned 31 entries with no `templates` folder and no `copier.yml`, the probe line says "The path `tests/test-repository-template.sh` is no file of the staging commit.", and `openspec/changes/archive/2026-11-27-234-use-github-workflows/proposal.md:10:infra holds no render of the template`, so no group of this repository can change the template and the criterion stays `pending-person`.
- The review finding on the confirmation of a skipped required check is fixed: steps 1 to 5 of the process of group 1 confirm before the change, on a scratch pull request, that the required check `PR title / Semantic PR title` keeps its success on the head commit while the newest run lists the job `PR title` as `skipped` and the pull request stays `MERGEABLE`.
- The first checks that the implementation runs against the real system are `mise exec -- actionlint` (`README.md:182:mise exec -- actionlint`), which must exit 0 with no error for `.github/workflows/pr-title-caller.yml`, `.venv/bin/zizmor --offline .github/workflows/` (`README.md:181:.venv/bin/zizmor --offline .github/workflows/`), which must report no finding, and `mise exec -- tests/test-ci-check-names.sh`, which must exit 0 with the same case count as before the change.
- The process calls `gh api`, `gh pr create`, `gh pr checks`, `gh pr view`, `gh pr edit`, `gh pr close`, `gh pr reopen`, `gh run list` and `gh run view`; each call needs a client of GitHub and a network, and reads a ruleset, a pull request, a check run or a workflow run of a repository of the owner, while `actionlint`, `zizmor` and `tests/test-ci-check-names.sh` need a checkout of the repository.
- The plan introduces no program: `actionlint`, `zizmor`, `gh`, `jq`, `git` and `bash` are image tools of the runner, while `mise` and `yq`, which `tests/test-ci-check-names.sh` calls, appear in neither the image tools nor the excluded tools of the runner, so the process runs on a workstation with the tools of `mise.lock` and `.venv`; a lint finding is the failure class `lint` with the action `repair`, a failed live `gh` step is `ci_infra` with the action `retry`, and no pod setting applies because the plan adds no job step.
- Not checked by this run: the billed minutes of dan-petty/homelab on 2026-11-26, the `squash_merge_commit_title` value that the API returns for dan-petty/homelab, that a job with a false `if` starts no runner, the inputs that the pinned release v0.2.0 of the reusable title workflow declares, and the live ruleset of infra; steps 1 to 5 of the process of group 1 confirm the live ruleset and the skipped required check before the change.

## Existing Tool Considered

GitHub's job-level `if` covers the need, because a false condition starts no runner. The title check itself is `amannn/action-semantic-pull-request` v6.1.4, the open, maintained action that the reusable workflow pins. The change adopts no new tool and writes no code, so it costs zero tokens and zero elapsed time to build, keep and fix.

## Dependencies

None.
