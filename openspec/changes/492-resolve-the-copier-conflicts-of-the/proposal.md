# Proposal

## Why

The Renovate pull request that updates the Copier template dan-petty/github-workflows from v0.8.15
to v0.11.0 cannot merge: `copier update` writes conflict markers into `.github/labels.yml` and
`github/repository.yaml`, because a person edited a line of each next to a line that the template
changed. The status `renovate/artifacts` fails and the job `Workflows / Lint` fails, because
yamllint cannot parse the labels file (#492).

## What Changes

- `.copier-answers.yml` gets `_commit: v0.11.0` and the two answers that hold the facts of this
  repository: `required_checks: CI gate`, and `scope_descriptions` with the 12 descriptions that
  `.github/labels.yml` holds today for the `scope/*` labels, the `ci` and `deps` ones included.
  Copier writes both with `copier update --data`, not by hand.
- `.github/labels.yml`, `github/repository.yaml` and `.github/CODEOWNERS` become the render of
  v0.11.0 with these answers. The two conflicts take the side `after updating`, and
  `.github/CODEOWNERS` takes the render of the template, because the template changed no line of it
  and `copier update` therefore keeps the hand-edited header.
- `.github/labels.yml` loses the `type/*`, `priority/*`, `status/*`, `release`, `needs-split`,
  `source/agent` and `budget/borrowed` labels: the package of devops-cli holds them, and the header
  of the template says so. It gains a `scope/docs` label and the two `autorelease:` labels, and each
  `scope/*` label gets the color `DCDCD6`, which the template writes. The answer `extra_labels`
  stays empty.
- `.github/workflows/pr-title.yml` and `.github/workflows/release.yml` get the pin of the release
  v0.11.0, `9472b541df86d5969c357a510dbca9cc9a89da30`, which the same `copier update` writes.
- `README.md` names the files that exist: the paragraph "Pin a release" no longer lists
  `.github/workflows/labels.yml` as a caller that the template renders, the section "Releases" names
  `.github/workflows/release.yml` in place of `release-caller.yml`, and the paragraph on the title
  names `.github/workflows/pr-title.yml` in place of `pr-title-caller.yml` and says that the Copier
  answer `scopes` holds the scopes of the caller and of the `scope/*` labels.
- Change the requirement `infra declares the scopes of its own titles` of the capability
  `pr-title-scopes`: the answer `scopes` of `.copier-answers.yml` holds the 10 scopes of an infra
  title other than `ci`, `deps`, `docs`, `main` and `spec`, and the template writes the `scope/*`
  labels of `.github/labels.yml` and the input `scopes` of `.github/workflows/pr-title.yml` from it.
  The requirement names `.github/workflows/pr-title-caller.yml`, a file that does not exist, and its
  first scenario reads that file, so the delta also names the caller that exists. The set of scopes
  does not change: the render holds the 13 labels `scope/ci`, `scope/deps`, `scope/docs` and the 10
  scopes of the answer, which is what the labels file holds today. The ruleset `main` still requires
  `CI gate` and `PR title / Semantic PR title`, so no other requirement changes.
- The change fits one pull request: 7 files of the repository and one spec delta, and the 4 commands
  of the checks run in a minute.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `pr-title-scopes`: the requirement `infra declares the scopes of its own titles` names the answer
  `scopes` and the two files that the template writes from it, in place of the hand-edited labels
  file and the caller `pr-title-caller.yml`, which does not exist.

## Impact

- Files: `.copier-answers.yml`, `.github/CODEOWNERS`, `.github/labels.yml`,
  `.github/workflows/pr-title.yml`, `.github/workflows/release.yml`, `github/repository.yaml`,
  `README.md`.
- Consumers: `devops repos onboard` applies the labels file and the settings baseline of this
  repository, and it only adds a label that GitHub does not hold, so the 7 label groups that leave
  the file stay on GitHub until the package of devops-cli owns them. The live ruleset `main` keeps
  the two required checks, so the gate of each pull request is unchanged.
- The next `copier update` of infra has nothing to merge, so Renovate closes its pull request of the
  template update or rebases it with no conflict.
- No consumer of infra follows this change: it changes no template of infra.

## Feasibility

Confirmed on 2026-12-09 against the real system: copier 9.19.1, git 2.55.0, yamllint 1.38.0, zizmor
1.33.1 and gitleaks from the devtools image.

- In a clone of `main`, `copier update --vcs-ref v0.11.0 --defaults --data 'required_checks=CI gate'
  --data 'scope_descriptions={...}'` printed `Updating to template version 0.11.0`, and
  `git status --porcelain` listed `M .copier-answers.yml`, `M .github/workflows/pr-title.yml`,
  `M .github/workflows/release.yml`, `UU .github/labels.yml` and `UU github/repository.yaml`: the two
  conflicts of the issue and no other file. The snapshot of the files of the Renovate pull request
  lists the same five paths, so the plan covers each file that its update touches.
- `git show :3:.github/labels.yml` and `git show :3:github/repository.yaml` of that state are byte for
  byte the render of `copier copy --vcs-ref v0.11.0 --defaults --data-file .copier-answers.yml
  https://github.com/dan-petty/github-workflows.git <dir>`, so the side `after updating` of each
  conflict is the render, and `git checkout --theirs` takes it.
- `.github/CODEOWNERS`: `templates/repository/.github/CODEOWNERS.jinja` holds the same three comment
  lines at v0.8.15 and at v0.11.0 (a clone of each tag), so `copier update` has no diff to apply to
  that file and keeps the two-line header of infra's hand-edited file, while the render of v0.11.0
  holds the three-line header. The plan therefore takes that one file from a render.
- On the committed result of that clone, `copier update --defaults` printed
  `Keeping template version 0.11.0` and `git status --porcelain` printed nothing: the next copier
  update of infra has nothing to merge.
- `git ls-files -z '*.yaml' '*.yml' | xargs -0 -r yamllint --strict` exited 0 on the render of
  `.github/labels.yml`, `github/repository.yaml` and `.copier-answers.yml`. `.github/CODEOWNERS` has
  no `.yml` or `.yaml` name, so the command of the job `Workflows / Lint` never reads it, and
  `yamllint --strict` on it exits 1 with `syntax error: expected alphabetic or numeric character, but
  found ' '`: the yamllint item of the acceptance is the two YAML files, not the CODEOWNERS file.
- `actionlint`, `git ls-files -z '*.sh' | xargs -0 -r shellcheck` and `zizmor --offline .github/`
  exited 0 on the tree of the change, and `scripts/private-data-scan.sh dir .` exited 0 with
  `no leaks found`.
- `copier.yml` of v0.11.0 gives `_skip_if_exists` the six paths `.github/renovate.json`,
  `.pre-commit-config.yaml`, `.devops/project.toml`, `version.txt`, `.release-please-manifest.json`
  and `release-please-config.json`, and not `openspec/config.yaml`; the render writes the placeholder
  `Product: <one line: what this repository makes, for whom, and its main constraints>.` there, and
  infra's file holds its own product line. So a `copier recopy --overwrite` would replace that line,
  and the plan does not use it.
- `.copier-answers.yml` at `main` holds `_commit: v0.8.15`, `required_checks: ''` and
  `scope_descriptions: {}`: the check `CI gate` and the 12 descriptions of the labels file are hand
  edits of the files, not answers. `labels.yml.jinja` writes `color: "DCDCD6"` for each `scope/*`
  label and takes each description from `scope_descriptions[scope]`, with its own text for `ci`,
  `deps` and `docs` as the default, so the answer holds no color and needs the `ci` and `deps` texts
  to keep them.
- `README.md:66` names `.github/workflows/labels.yml`, `README.md:75` names `release-caller.yml` and
  `README.md:89` names `pr-title-caller.yml`. `templates/repository/.github/workflows/` of v0.11.0
  holds `pr-title.yml.jinja` and `release.yml.jinja` and no labels workflow, and
  `git ls-files .github/workflows` of infra lists `ci.yml`, `pr-title.yml` and `release.yml`, so the
  three names are stale.
- `openspec list --specs` lists 25 capabilities, and `pr-title-scopes` holds the one requirement
  `infra declares the scopes of its own titles`. Its second sentence and its first scenario name
  `.github/workflows/pr-title-caller.yml`, which does not exist, so the scenario cannot pass on
  `main`; the delta names `.github/workflows/pr-title.yml` there. The command of that scenario, with
  the corrected path, exits 0 on `main` and on the tree of this change, and the render holds
  `scope/security`, `scope/terraform`, `scope/templates` and `scope/tools` with each other scope
  label, so the set of scopes is unchanged.
- `openspec validate --strict` of this change refused `skip_specs: true` with the INFO line
  `skip_specs is set in .openspec.yaml: change declares no spec-level behavior changes, zero deltas
  accepted`, so the change carries the delta above.

## Existing Tool Considered

Copier 9.19.1, the tool of the template (`_min_copier_version: "9.2.0"` in its `copier.yml`) and
the tool that Renovate already runs on `.copier-answers.yml`, does the whole change: it writes the
answers, the pins and the render of each generated file, and `git` takes the side `after updating` of
each conflict. yamllint 1.38.0 is the check of the job `Workflows / Lint`. Both are open and
maintained, and the project already uses them, so the change adds no program, no script and no
`Makefile` (the repository has none), at no build cost.

The change deletes no internal code. It deletes content of three files that the template owns: the
`type/*`, `priority/*`, `status/*` and roadmap label groups of `.github/labels.yml`, the hand-written
comment of the required status checks rule of `github/repository.yaml`, and the two-line header of
`.github/CODEOWNERS`.

## Dependencies

None.
