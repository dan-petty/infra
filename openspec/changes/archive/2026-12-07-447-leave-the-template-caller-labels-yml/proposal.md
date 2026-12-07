# Proposal

## Why

The package rule of `renovate/base.json:213-219` turns off the github-actions manager for the two callers that the repository template of dan-petty/github-workflows renders, so that each pin has one owner (#225). dan-petty/github-workflows#165 adds a third rendered caller, `.github/workflows/labels.yml`, whose pin the copier update moves with the other files of the template. Without the third file in the rule, Renovate opens a pull request for that pin next to the copier update, and the two conflict (#447).

## What Changes

- Add `.github/workflows/labels.yml` to `matchFileNames` of the package rule of `renovate/base.json:213-219` that sets `enabled: false` for `dan-petty/github-workflows` under the github-actions manager, and name the file in the `description` of that rule, so that the rule leaves the pin in each of the three rendered callers to the copier update.
- Extend the `callers` list of `tests/test-renovate-presets.sh` (line 144) and the comment above the case (lines 138-143) to the three files, so that the case fails until the rule names the new caller and an exact list stops a later edit from dropping one.
- Name the three rendered callers in the paragraph on pin ownership of `README.md` (lines 63-72) and in the two places of `renovate/README.md` that name the two callers today (lines 71-75 and 97-98).
- Change the text of the requirement `Renovate leaves the template callers to the copier update` of the capability `renovate-copier` so that it names `.github/workflows/labels.yml` with the other two callers, and keep its scenario `The preset names each caller of the template`.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `renovate-copier`: Renovate leaves the template callers to the copier update

## Impact

- Code: `renovate/base.json`
- Tests: `tests/test-renovate-presets.sh`
- Documents: `README.md`, `renovate/README.md`

## Feasibility

- The premise of the issue holds at the staged commit: `jq -c '.packageRules[] | select(.matchPackageNames == ["dan-petty/github-workflows"] and .enabled == false) | .matchFileNames' renovate/base.json` prints `[".github/workflows/pr-title.yml",".github/workflows/release.yml"]` (jq 1.8.2), and `tests/test-renovate-presets.sh` prints `ok   renovate/base.json: Renovate leaves each caller of the template to the copier update` and `17 of 17 cases passed`. So the rule names two callers and the test asserts those two.
- The rule itself: `read_file` of `renovate/base.json` lines 213 to 219 showed the one rule with `matchPackageNames: ["dan-petty/github-workflows"]` and `enabled: false`, its `description` at line 214 that names `.github/workflows/pr-title.yml` and `.github/workflows/release.yml`, and its `matchFileNames` at line 216. So the change edits one rule and adds none.
- The new caller is no file of the repository yet: `git ls-files .github/workflows` prints five files, `ci.yml`, `pr-title-caller.yml`, `pr-title.yml`, `release-caller.yml` and `release.yml`, and no `labels.yml`. Renovate matches `matchFileNames` against the files of the repository that it scans, so a name that no repository holds matches no update: the change adds no pull request until the template renders the caller.
- The case that asserts the rule: `read_file` of `tests/test-renovate-presets.sh` lines 138 to 156 showed the list `callers='[".github/workflows/pr-title.yml", ".github/workflows/release.yml"]'` at line 144 and the jq `($callers - (.matchFileNames // []) == []))` at line 150, so each name of the list must be in `matchFileNames` of a rule that turns off the github-actions manager for `dan-petty/github-workflows`, and the case prints `FAIL renovate/base.json: Renovate moves a caller of the template: $callers` when one name is missing.
- The documents: `read_file` of `README.md` lines 63 to 72 showed the sentence at lines 66-68 that names the callers `.github/workflows/pr-title.yml` and `.github/workflows/release.yml` as the ones that the copier update moves, and `read_file` of `renovate/README.md` lines 58 to 107 showed the same two names at lines 71-73 (the rule) and at lines 97-98 (the `copier recopy` step of a repository that moves to dan-petty/github-workflows).
- The check that runs the test: `read_file` of `.github/workflows/ci.yml` lines 198 to 213 showed the call `tests/test-renovate-presets.sh 2` at line 209 of the job `Repository checks`, and `read_file` of lines 215 to 229 showed `- repository-checks` in `needs` of the job `gate` at line 229, so the check `CI gate` of the pull request reports the preset test.
- The render of `.github/workflows/labels.yml` comes from the issue and was not confirmed against dan-petty/github-workflows: the checkout holds no clone of that repository, and the read-only snapshot of the issues and pull requests that this run holds covers dan-petty/infra only. The plan relies on no file of the other repository: the rule and the test name a path, and a path that the template does not render changes nothing.
- The premise of the dependency holds: the rule matches a file name only, so it changes no update of a repository that holds no such file; the change can merge before dan-petty/github-workflows#165, as the issue states.
- The paragraph of `README.md` that this change edits also says at lines 68-70 that infra holds no render of the template, and the tree holds `.github/workflows/pr-title.yml` and `.github/workflows/release.yml` rendered at the tag `v0.8.15` (`.copier-answers.yml`, commit `38356c6`). That sentence is a separate defect and no task of this change rewrites it.
- First checks against the real system: `tests/test-renovate-presets.sh` exits 0 with `17 of 17 cases passed` at the staged commit, and the jq command of the acceptance criteria prints the two callers. After the change the case list stays at 17 and the jq prints three.
- Preconditions of those calls: a checkout of the repository, `bash` and `jq` on `PATH`, and no network. The script reads the local presets with jq only; no case calls a manager, a registry or the GitHub API.
- Failure class of the verify: a jq filter that exits non-zero or prints false makes its case print `FAIL` and the script exit 1 after the count of the passed cases, so a missing name fails the pull request through the job `Repository checks` and the check `CI gate`.

## Existing Tool Considered

Renovate (https://github.com/renovatebot/renovate, AGPL-3.0, maintained, last activity 2026-12-06) covers the need: the repository already extends `renovate/base.json`, and a package rule with `matchFileNames` and `enabled: false` gives each file one owner. Renovate does not add a rendered caller to the rule by itself, so a person names each caller by hand; this change adds one name to the rule, to the preset test and to the two documents. The change builds no code, so it has no build cost, and it deletes no internal code.

## Dependencies

None.
