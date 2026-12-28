# Tasks

## 1. Name the root of the settings

Kind: documents.

- [x] 1.1 Name the root in the requirement of `ci-check-names` and in each text of the repository, and delete the plan of #175.
  - Verification: `$ git grep -nE 'github/repository\.ya?ml' -- ':!openspec/changes' ':!CHANGELOG.md'` prints nothing
