# Tasks

## 1. The documents

Kind: other.

- [x] 1.1 Describe `devops tf converge` in the README of the root, and fix the text on #382
  - Verification: `$ git grep -n 'devops tf converge' tf/github/dan-petty/README.md` prints the section "Converge" and the plan section
- [x] 1.2 Remove the instruction to move the rules or to apply by hand from the README of the root, the README of the module and README.md
  - Verification: `$ git grep -nE 'Steps of the owner|Plan and apply by the owner|devops tf apply tf/github' -- '*.md'` prints only the line that forbids `devops tf apply` on this root
- [x] 1.3 Update the spec `tf-github-root` to the new text
  - Verification: `$ devops openspec check` exits 0
