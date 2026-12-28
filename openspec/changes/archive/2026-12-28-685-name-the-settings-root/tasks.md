# Tasks

## 1. Name the root of the settings

Kind: documents.

- [x] 1.1 Name the root in the requirement of `ci-check-names` and in each text of the repository, and delete the plan of #175.
  - Verification: `$ git grep -nE 'github/repository\.ya?ml' -- ':!openspec/changes' ':!CHANGELOG.md'` prints nothing

## 2. Let the template own the Pages workflow

Kind: other.

- [x] 2.1 Set the answer `pages_workflow: true` and take the file of the render.
  - Verification: `$ uvx --from copier==9.19.2 copier copy --defaults --vcs-ref v0.28.3 --data pages_workflow=true https://github.com/dan-petty/github-workflows.git "$DIR" && cmp "$DIR/.github/workflows/pages.yml" .github/workflows/pages.yml`
