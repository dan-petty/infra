# Tasks

## 1. The import blocks and the entry

Kind: behavior.

- [x] 1.1 Write the failing test: the output `imports` holds the repository ID of each entry and the ruleset ID of an entry with a `ruleset_id`
  - Verification: `$ tests/test-tf-github-root.sh` failed on the key `ruleset_id` before the code, and now prints `Success! 4 passed, 0 failed.`
- [x] 1.2 Add the blocks, the key `ruleset_id`, the variable `import_existing` and the output `imports`
  - Verification: `$ tofu -chdir=tf/github/dan-petty init -backend=false -input=false -lockfile=readonly` and `tofu -chdir=tf/github/dan-petty validate` report `Success! The configuration is valid.`
- [x] 1.3 Add the entry `dotfiles` with the live values
  - Verification: a scratch copy of the root with no backend printed `Plan: 4 to import, 0 to add, 0 to change, 0 to destroy.`

## 2. The checks and the documents

Kind: other.

- [x] 2.1 Pass the format and lint checks
  - Verification: `$ tofu fmt -check -recursive tf/` and `tflint --recursive --config "$PWD/.tflint.hcl"` print no finding
- [x] 2.2 Describe the import blocks and the order to add an entry in the README of the root
  - Verification: `$ git grep -n 'import_existing' tf/github/dan-petty/README.md` prints the line

## Follow-up

- dan-petty/infra#243: the entries of the other public repositories.
- Pending a person: move `code_quality` of the live ruleset `main` of `dan-petty/dotfiles` to a ruleset `quality`, run `devops tf plan tf/github/dan-petty`, apply the saved plan, and run `devops tf drift tf/github/dan-petty` (script in a comment of #242).
