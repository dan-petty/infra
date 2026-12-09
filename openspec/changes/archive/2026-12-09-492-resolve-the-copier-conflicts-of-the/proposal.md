# Proposal: #492

## Why

The Renovate update of the Copier template dan-petty/github-workflows from v0.8.15 to v0.11.0 made 2 merge conflicts, in `.github/labels.yml` and in `github/repository.yaml`, and Renovate committed the conflict markers. The status `renovate/artifacts` failed, `yamllint` could not parse `.github/labels.yml`, and the update could not merge (#492).

The template owns each file that it renders. Repository facts belong in the answers of `.copier-answers.yml`. Three generated files held hand edits: `.github/labels.yml` (labels of devops-cli and scope descriptions), `github/repository.yaml` (the required check `CI gate` and comments that name the files `release-caller.yml`) and `.github/CODEOWNERS`. The new header comments of v0.11.0 sat next to these hand edits, so Copier could not merge them.

## What Changes

- Run `copier update --vcs-ref v0.11.0` with the answers `scope_descriptions` and `required_checks` set. `.copier-answers.yml` holds `_commit: v0.11.0`, the scope descriptions that the labels file held by hand, and the required check `CI gate` that `github/repository.yaml` held by hand.
- Take the render of the template for `.github/labels.yml`, `github/repository.yaml` and `.github/CODEOWNERS`. The labels file drops the type, priority, status, source and budget labels of devops-cli: the package of devops-cli declares them, and `devops repos onboard` creates them.
- Move the pins of `.github/workflows/pr-title.yml` and `.github/workflows/release.yml` to the commit of v0.11.0.
- Fix the text of `README.md` that named the files `pr-title-caller.yml`, `release-caller.yml` and a labels workflow, which do not exist. The scopes now come from the answer `scopes`, and the paragraph on pin ownership names only the two callers that the tree holds.
- The change alters configuration files that the template renders and documentation. It alters no behavior that a consumer observes, so it has no spec delta (`skip_specs: true`).
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None (configuration and documentation only).

## Impact

- Files: `.copier-answers.yml`, `.github/CODEOWNERS`, `.github/labels.yml`, `.github/workflows/pr-title.yml`, `.github/workflows/release.yml`, `github/repository.yaml`, `README.md`
- The next template update has nothing to merge in the three generated files, because each holds the render of the template.
- After the merge, `_commit` is v0.11.0, so Renovate rebases the open update of the template or closes it.

## Feasibility

- The premise holds: before the change, `.github/labels.yml` and `github/repository.yaml` held conflict markers from the Renovate update, and `yamllint --strict` failed on `.github/labels.yml`.
- Render check with Copier 9.19.1, the tool that Renovate already uses for this template: `copier copy --vcs-ref v0.11.0 --defaults --trust --data-file .copier-answers.yml https://github.com/dan-petty/github-workflows.git <empty-dir>` renders the template with the answers of this tree. `diff` of the render against `.github/labels.yml`, `github/repository.yaml`, `.github/CODEOWNERS`, `.github/workflows/pr-title.yml` and `.github/workflows/release.yml` prints no difference for each of the five files.
- `yamllint --strict .github/labels.yml github/repository.yaml .copier-answers.yml .github/workflows/pr-title.yml .github/workflows/release.yml` (yamllint 1.38.0) exits 0.
- `grep -rn '^<<<<<<<\|^>>>>>>>' .github github README.md .copier-answers.yml` prints no line, so no conflict marker remains.
- `git ls-files .github/workflows` prints `ci.yml`, `pr-title.yml` and `release.yml`, so the old file names in `README.md` named files that do not exist.

## Existing Tool Considered

Copier (https://github.com/copier-org/copier, MIT, maintained) covers the need: `copier update` renders each generated file from the template and the answers, and Renovate already runs it for this template. The change builds no code and deletes no internal code. Hand edits of generated files are the cause of the conflict, and the answers replace them.
