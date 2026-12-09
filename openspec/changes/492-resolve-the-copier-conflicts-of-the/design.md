# Design

## Context

The template of dan-petty/github-workflows owns each file of `templates/repository/`: `copier
update` and `copier recopy` write it again from the answers, and the answers of `.copier-answers.yml`
hold the facts of the repository (`copier.yml` of v0.11.0, the comment of `_skip_if_exists`). infra
holds `_commit: v0.8.15`, `required_checks: ''` and `scope_descriptions: {}`, and it edited
`.github/labels.yml`, `github/repository.yaml` and `.github/CODEOWNERS` by hand instead. v0.11.0
changed the header comment of the first two files, so each hand-edited line sits next to a changed
line and the three-way merge of `copier update` cannot take either side. See proposal.md "Why".

## Goals / Non-Goals

- Goal: each of the three files equals the render of v0.11.0 with the answers of this repository, and
  the facts that they hold today live in the answers.
- Goal: the requirement `infra declares the scopes of its own titles` of `pr-title-scopes` names the
  answer that holds the scopes and the two files that exist, so that a reader and the check of a
  title agree on one source.
- Goal: the next `copier update` of infra applies no change, so Renovate opens no conflict.
- Goal: the commands of the two jobs that the change touches pass (README.md, "Checks").
- Non-goal: a change of the template dan-petty/github-workflows. The conflict is infra's hand edit,
  and the template's files are correct.
- Non-goal: an edit of `openspec/config.yaml`, which is a template file that infra edited by hand and
  that v0.11.0 does not change. The template does not hold it in `_skip_if_exists`, so the plan
  records a follow-up instead of a change of that file.
- Non-goal: a change of the live labels or of the live ruleset. `devops repos onboard` applies the
  files, and this change only writes them.

## Decisions

- **Set the two answers with `copier update --vcs-ref v0.11.0 --data`, not by an edit of the files.**
  Copier writes `.copier-answers.yml` and the render in one run, and the header of that file asks for
  `copier update --data`. The two answers are `required_checks` (`CI gate`, the check that the
  ruleset `main` requires today) and `scope_descriptions` (the 12 descriptions of the `scope/*`
  labels, `ci` and `deps` included).
- **Resolve the two conflicts with the side `after updating`, which is the render.** In the state
  that `copier update` leaves, `git show :3:<path>` of each conflicted path is byte for byte the
  render of `copier copy --vcs-ref v0.11.0 --defaults --data-file .copier-answers.yml`, so
  `git checkout --theirs` takes the render and keeps no hand edit (proposal.md, "Feasibility").
- **Take `.github/CODEOWNERS` from a `copier copy` render.** `copier update` writes a file only when
  the template changed it between the two tags; the template's copy of `CODEOWNERS.jinja` is the same
  at v0.8.15 and at v0.11.0, so the hand-edited two-line header stays and the acceptance of the
  issue fails. A render of v0.11.0 into a temporary folder gives the file, and `copier copy
  --data-file .copier-answers.yml` gives the same answers as the update.
- **Keep the `ci` and `deps` descriptions in the answer.** The template writes its own text for those
  two scopes when the answer holds none, and the file holds a longer text today. The answer takes the
  two, so the render keeps them, and no other description changes.
- **Keep `extra_labels` empty and let the 7 label groups go.** The header of the template says that
  the workflow labels come from devops-cli, and the issue says the same. The template writes the
  `scope/*` labels from `scopes` and the `autorelease:` labels from `release_flow`, and no answer
  holds a label of another kind except `extra_labels`, which would give each such label a color and a
  description that no file of this repository holds today.
- **Let each `scope/*` label take the color `DCDCD6`.** `labels.yml.jinja` writes that color for each
  scope label and the answer holds no color, so the per-label colors of the hand-edited file cannot
  be an answer. The template's rule is one gray for each scope label, as in devops-cli.
- **Fix the README names and the sentence that says the caller reads the labels file.** The caller
  `.github/workflows/pr-title.yml` takes its scopes from the answer `scopes`, and the labels file
  takes them from the same answer, so a new scope label no longer needs an edit of the caller: one
  `copier update --data scopes=<scopes>` writes both.
- **Run the commands of README.md, "Checks" and add no test.** The change adds no behavior to a
  script of this repository; the proof is the equality of the three files with the render, the
  `copier update` that applies nothing, and the commands of the jobs `Workflows / Lint` and
  `Private-data guard`.
- **MODIFY the requirement `infra declares the scopes of its own titles` of `pr-title-scopes`, and
  add no capability.** That requirement already owns the scopes of the title and of the labels file,
  and this change moves their source into the answer `scopes`, so the delta belongs to it. It also
  names the caller `.github/workflows/pr-title-caller.yml`, which does not exist and which its first
  scenario reads, so the delta names `.github/workflows/pr-title.yml`. The requirement text stays
  under the 500 characters that `openspec validate --strict` allows, and the delta keeps the three
  scenarios, so the check asks for no new behavior task.

## Rejected alternatives

- **`copier recopy --skip-answered --defaults --overwrite --vcs-ref v0.11.0` to write each template
  file at once.** `openspec/config.yaml` is not in `_skip_if_exists` of v0.11.0, and the render
  writes the placeholder line `Product: <one line: what this repository makes, for whom, and its main
  constraints>.`, while infra's file holds its own product line in the `context` block. The recopy
  would replace that line, and it would also write `.github/renovate.json`,
  `.pre-commit-config.yaml`, `.devops/project.toml`, `version.txt`, `.release-please-manifest.json`
  and `release-please-config.json` only where the repository lacks them, so it buys nothing for the
  three files of this change.
- **Hand-edit the header of `.github/labels.yml` and `github/repository.yaml` to the text of v0.11.0
  and keep the labels.** That is the same class of hand edit that causes this issue: the next
  template change of either file conflicts again, and the labels file keeps the labels that the
  package of devops-cli owns.
- **Keep the hand-edited header of `.github/CODEOWNERS`.** The acceptance of the issue requires the
  render, and the header of the render names the answer `code_owner`, which is the fact of this file.
- **Answer `scopes` with the labels of the file.** The answer holds the 10 scopes of the file other
  than `ci` and `deps`, and the template always writes a label for `ci`, `deps` and `docs`, so the
  answer is already the set of the file and needs no change.
- **Edit `.copier-answers.yml` by hand and run `copier update --defaults`.** Copier writes that file
  from the answers of its own run, so a hand edit is lost at the next update, and the header of the
  file forbids it.
- **A script or a `Makefile` target that compares the three files with a render.** The repository has
  no `Makefile` and names no such command (README.md, "Checks"), and the comparison is two commands
  that an agent runs once, so a script would add code to keep for no check that CI runs.
- **A new capability for the answers of the template.** `openspec list --specs` shows that
  `pr-title-scopes` already owns the scopes of the title, and a new capability would restate them.
  A new requirement also needs a scenario, and the check of this repository asks for a `behavior`
  group whose test names each new scenario (the proposal of #239 in `openspec/changes/archive/`
  records that refusal); this change adds no behavior to a script, so it carries no such group.

## Risks / Trade-offs

- **The labels file no longer names the `type/*`, `priority/*`, `status/*` and roadmap labels, and
  `devops repos onboard` only adds a label that GitHub lacks.** → The labels stay on GitHub until the
  package of devops-cli owns them, and the issue states that it does; no pull request loses a label.
- **Each `scope/*` label changes its color to `DCDCD6` at the next `devops repos onboard`.** → The
  template's rule is one gray for each scope label, and the header of the file says so; the color is
  no fact of this repository that an answer could hold.
- **`openspec/config.yaml` is a template file that infra edited by hand and that is not in
  `_skip_if_exists`.** → v0.11.0 changes no line of it, so this change leaves it alone; a follow-up
  issue of dan-petty/github-workflows adds it to `_skip_if_exists`, because the next template change
  of that file conflicts as #225 describes.
- **`copier update` needs a clean git tree and a network to github.com.** → The implementer commits or
  stashes before the update, and the checks of the last task run on the committed tree.

## Migration Plan

- The pull request changes files of infra only, so no consumer follows it.
- After the merge, the copier manager of Renovate reads `.copier-answers.yml` at v0.11.0, which is
  the newest release of the template, and closes its pull request of the update; when it rebases that
  pull request instead, the rebase holds no conflict, because the files equal the render.
- Rollback: revert the commit. `.copier-answers.yml` returns to v0.8.15 and each file returns to its
  hand-edited content, which is the state of `main` before the change.

## Open Questions

None that change the plan. The missing `_skip_if_exists` entry for `openspec/config.yaml` is work
that this issue does not ask for, and `tasks.md` names it as a follow-up issue.
