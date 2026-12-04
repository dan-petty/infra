# Tasks

## 1. Config and retry limit

Kind: other.

- [x] 1.1 Make `openspec/config.yaml` equal to the template of dan-petty/github-workflows except the line "Product:"
  - Verification: `diff <(sed '/^  Product:/,/^  private data\.$/d' openspec/config.yaml) <(sed '/^  Product:/d' template-config.yaml)` prints nothing, where the template is read with `devops gh api repos/dan-petty/github-workflows/contents/templates/repository/openspec/config.yaml`
- [x] 1.2 Say "1 retry, then stop" in `helm/README.md`, `tf/github/dan-petty/README.md` and the tasks of the open changes 169 and 175
  - Verification: `grep -rnIE '2 failed|at most 2 times|2 retries' . --exclude-dir=.git --exclude=CHANGELOG.md --exclude-dir=archive` prints nothing

## 2. Valkey README

Kind: other.

- [x] 2.1 Give the steps of the `--enable-helm` change in `k8s/bases/valkey/README.md`: the comparison, the edit, the person merge, the command with its dry run, 1 retry and the check of a second agent
  - Verification: `$ pre-commit run --files k8s/bases/valkey/README.md` exits 0

## 3. Checks

Kind: other.

- [x] 3.1 Run the checks of the changed files
  - Verification: `$ openspec validate 414-person-list-one-retry --strict` exits 0 and `$ pre-commit run --all-files` exits 0
