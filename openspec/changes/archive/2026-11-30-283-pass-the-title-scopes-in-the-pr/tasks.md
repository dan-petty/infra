# Tasks

## 1. The title caller

Kind: other.

- [x] 1.1 In `.github/workflows/pr-title-caller.yml`, pin `pr-title.yml` at the commit of `v0.4.0`, pass the input `scopes`, remove `contents: read` and correct the comment
  - Verification: `mise exec -- actionlint` and `.venv/bin/zizmor --offline .github/workflows/` exit 0 with no finding
- [x] 1.2 Check the caller against the inputs of the called workflow
  - Verification: in a scratch git folder that holds `pr-title.yml` of the tag `v0.4.0` and the caller, with `uses: ./.github/workflows/pr-title.yml`, `mise exec -- actionlint` exits 0, and it refuses the caller of `main` with `input "scopes" is required`
- [x] 1.3 Check that the input agrees with the labels file
  - Verification: the command of the scenario "The scopes of the issue titles" exits 0

## 2. The documents

Kind: other.

- [x] 2.1 In README.md, "Releases", describe the input `scopes` of the caller and the squash title, and remove the check of the commit subject
  - Verification: `git grep -n 'commit of a pull request with one commit' -- README.md` prints nothing
- [x] 2.2 In the head comment of `.github/labels.yml`, say to add the name of a new `scope/*` label to the input `scopes` of the caller
  - Verification: `git grep -n 'pr-title-caller.yml' -- .github/labels.yml` prints one line, and `.venv/bin/yamllint --strict .github/labels.yml` exits 0

## Live checks

- On the pull request, `PR title / Semantic PR title` passes with a scope of the list.
- A title with a scope that the caller does not list makes a new `PR title / Semantic PR title` fail.
- Two title changes within some seconds leave no cancelled run of the title check on the head commit.
