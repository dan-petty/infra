# Design

## Context

See `proposal.md`, "Why". The state that the approach builds on:

- One rule of `renovate/base.json` (lines 213-219) turns off the github-actions manager for
  `dan-petty/github-workflows` in `.github/workflows/pr-title.yml` and `.github/workflows/release.yml`,
  and its `description` names the same two files.
- `tests/test-renovate-presets.sh` holds the same two paths in the list `callers` (line 144) and
  asserts that a rule with `enabled: false` for the github-actions manager and the package
  `dan-petty/github-workflows` names each of them (lines 146-151).
- `README.md` (lines 66-68) and `renovate/README.md` (lines 71-73 and 97-98) name the two callers as
  the files whose pins the copier update moves.
- The repository holds no `.github/workflows/labels.yml` (`git ls-files .github/workflows` lists five
  files), and the template of dan-petty/github-workflows renders it only from
  dan-petty/github-workflows#165 on.

## Goals / Non-Goals

- Goal: one rule, one preset case and the two documents name the three callers that the template
  renders, so that Renovate opens no pull request for the pin of the new caller.
- Non-goal: the render of `.github/workflows/labels.yml` itself, which is dan-petty/github-workflows#165
  and lands in that repository, not here.
- Non-goal: the sentence at `README.md:68-70` that says infra holds no render of the template, which
  the tree contradicts (`.copier-answers.yml` at `v0.8.15`, `.github/workflows/pr-title.yml` and
  `.github/workflows/release.yml` from commit `38356c6`). The correction restates the ownership of
  infra's own callers `ci.yml`, `pr-title-caller.yml` and `release-caller.yml`, which is a separate
  item; see "Rejected alternatives".
- Non-goal: the copier rules of the preset (its branch, its schedule, its group), which #225 and #343
  already set and this change keeps.

## Decisions

- **Add `.github/workflows/labels.yml` to the `matchFileNames` of the existing rule, first in the
  list, and name it in the `description`.** The rule at `renovate/base.json:213-219` is the one place
  that states the ownership of the rendered callers, and the paths are in alphabetical order, so the
  array that the acceptance criteria print is the array of the file.
- **Add the name before the template renders the caller.** `matchFileNames` matches the files of the
  repository that Renovate scans, and `git ls-files .github/workflows` holds no `labels.yml`, so the
  rule matches no update today and starts to match the pin of the new caller at the first copier
  update that renders it. The change therefore waits on no release of dan-petty/github-workflows and
  merges in either order.
- **Extend the list `callers` of `tests/test-renovate-presets.sh` (line 144) and the comment above the
  case (lines 138-143).** The case compares the list with `matchFileNames` of the rule
  (`($callers - (.matchFileNames // []) == [])`, line 150), so the third name makes the case fail until
  the rule names it, and the exact list stops a later edit from dropping one of the three. The number
  of cases stays 17, because the list grows inside one case.
- **Keep the relation of the case as "each caller of the list is in `matchFileNames`" and do not
  tighten it to equality.** The case asserts that Renovate leaves each rendered caller to the copier
  update; a path that the rule also disables is no rendered caller, and the jq command of the
  acceptance criteria states the exact array of the rule.
- **Name the third caller in the sentence of `README.md:66-68` and in the two places of
  `renovate/README.md` (lines 71-73 and 97-98).** Both documents describe this rule, and a reader of
  either would otherwise read that the template renders two callers. The paragraph of `README.md` is
  rewrapped to the width of the file (at most 100 characters per line).
- **Keep the name of the requirement `Renovate leaves the template callers to the copier update` and
  the name of its scenario `The preset names each caller of the template`.** The behavior stays "the
  rule leaves each rendered caller to the copier update"; only the set of files grows, so the delta
  is a MODIFIED requirement with its full new text and no renamed or added requirement.

## Rejected alternatives

- **Add a second package rule for `.github/workflows/labels.yml`.** `tests/test-renovate-presets.sh:147`
  reads `any(.packageRules[]; ...)`, so a second rule would pass the case, but the file would then have
  two statements of one owner, and the issue names one rule with three file names.
- **Wait for the release of dan-petty/github-workflows#165 before editing the rule.** The rule matches
  no file until the template renders the caller, so waiting protects nothing at the moment the caller
  arrives, and it adds a cross-repository wait to a two-line edit; the issue records the dependency as
  none.
- **Leave `tests/test-renovate-presets.sh` alone and rely on the jq command of the acceptance
  criteria.** The jq command runs once by hand; a later pull request could remove the third name from
  `matchFileNames` and no check of the repository would fail.
- **Tighten the case to `(.matchFileNames // []) == $callers`.** The case then fails on a legitimate
  fourth rendered caller until someone edits the test, and the assertion that the issue asks for is
  that each caller is left to the copier update. The exact array is the acceptance criterion of the
  rule, and its jq command states it.
- **Leave `renovate/README.md` unchanged.** Lines 71-75 describe this rule with the two callers, and
  lines 97-98 say that `copier recopy` renders `pr-title.yml` and `release.yml`; after the change both
  sentences name two of the three callers that the template renders.
- **Rewrite the sentence at `README.md:68-70` in this change.** The item names the callers that the
  template renders; the claim that infra holds no render of the template is a separate defect of the
  same paragraph (commit `38356c6` added `.github/workflows/pr-title.yml` and
  `.github/workflows/release.yml` and `.copier-answers.yml`), and its correction restates which of
  infra's callers Renovate moves. A change that rewrites it also needs the owner decision on the
  render of infra itself, so it belongs to its own item.

## Risks / Trade-offs

- The template may render the caller at another path than `.github/workflows/labels.yml`, and the rule
  would then match nothing. The first copier update that holds the file shows the real path in its
  diff, and one more name in `matchFileNames`, `callers` and the two documents fixes it; until then
  the rule changes no update, so nothing breaks.
- The preset case asserts membership and not equality, so a fourth name in `matchFileNames` passes it.
  The rule states the exact array in its `description` and in `matchFileNames`, and the jq command of
  the issue prints it for the reviewer.

## Migration Plan

- A consumer extends `github>dan-petty/infra//renovate/base` with no ref (`renovate/README.md:9`), so
  Renovate reads the preset from the default branch: the rule applies to its next run after the merge.
  No release of infra and no pin move is needed, and no consumer file changes.
- Rollback: revert the commit. The rule then names two files again, and the preset case passes only
  after the test's list is reverted with it.

## Open Questions

None.
