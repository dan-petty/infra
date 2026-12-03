# Tasks

## 1. Documents, comments and the config

Kind: other.

- [x] 1.1 Rewrite each person-only project step in the documents, the comments and the open changes with an agent, a command, a limit and a review
  - Verification: `git grep -nEi 'a person (runs|removes|deletes|sets|decides|writes|pauses|moves)|by hand' -- . ':!CHANGELOG.md' ':!openspec/changes/archive'` lists only hits that the pull request body explains
- [x] 1.2 Make `openspec/config.yaml` equal to the template of dan-petty/github-workflows except the first line of context
  - Verification: `diff <(sed '/^  Product:/d' openspec/config.yaml) <(sed '/^  Product:/d' template-config.yaml)` prints nothing, where the template is read with `devops gh api repos/dan-petty/github-workflows/contents/templates/repository/openspec/config.yaml`

## 2. Specs

Kind: other.

- [x] 2.1 Change the actor of the live checks and two scenario titles, and add the scenario of the review
  - Verification: `openspec validate 411-give-person-steps-to-agents --strict` exits 0

## 3. Checks

Kind: other.

- [x] 3.1 Run the checks of the changed files
  - Verification: `pre-commit run --all-files` exits 0, and `bash tests/test-service-repos.sh`, `bash tests/test-tf-github-resources.sh` and `bash tests/test-renovate-presets.sh` exit 0
