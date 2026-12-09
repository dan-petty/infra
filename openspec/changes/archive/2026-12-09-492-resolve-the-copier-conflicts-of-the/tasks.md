# Tasks

## 1. Update the template with the repository facts in the answers

Kind: manifest. Reads: `.copier-answers.yml`. Changes: `.copier-answers.yml`, `.github/CODEOWNERS`, `.github/labels.yml`, `.github/workflows/pr-title.yml`, `.github/workflows/release.yml`, `github/repository.yaml`.

- [x] 1.1 Run `copier update --vcs-ref v0.11.0` with the answers `scope_descriptions` and `required_checks` set, and take the render of the template for `.github/labels.yml`, `github/repository.yaml` and `.github/CODEOWNERS`.
  - Verification: `$ grep -E '^(_commit|required_checks):' .copier-answers.yml` prints `_commit: v0.11.0` and `required_checks: CI gate`.
  - Verification: `$ grep -rn -E '^(<<<<<<<|>>>>>>>)' .github github .copier-answers.yml` prints no line.
- [x] 1.2 Render v0.11.0 with the answers of the tree into an empty folder and compare the five rendered files with the tree.
  - Verification: `$ copier copy --vcs-ref v0.11.0 --defaults --trust --data-file .copier-answers.yml https://github.com/dan-petty/github-workflows.git "$OUT"` exits 0, and `for f in .github/labels.yml .github/CODEOWNERS .github/workflows/pr-title.yml .github/workflows/release.yml github/repository.yaml; do diff "$OUT/$f" "$f"; done` prints nothing.
- [x] 1.3 Check the syntax of the touched files.
  - Verification: `$ yamllint --strict .github/labels.yml github/repository.yaml .copier-answers.yml .github/workflows/pr-title.yml .github/workflows/release.yml` exits 0.

## 2. Fix the README text

Kind: documents. Reads: `README.md`. Changes: `README.md`.

- [x] 2.1 In `README.md`, name `.github/workflows/pr-title.yml` and `.github/workflows/release.yml` where the text named `pr-title-caller.yml` and `release-caller.yml`, and say that the scopes of the title check come from the Copier answer `scopes`, changed with `copier update --data scopes=<scopes>`.
  - Verification: `$ grep -c -E 'pr-title-caller|release-caller' README.md` prints 0.

## Workflow follow-up

- Pending an agent: after the merge, read the state of the Renovate update of the template with `devops gh pr list --search 'copier' --state all`, and post one comment on the issue with the result: Renovate rebased the update with no conflict, or closed it.
