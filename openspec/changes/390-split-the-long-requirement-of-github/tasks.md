# Tasks

## 1. The spec

Kind: other.

- [x] 1.1 Show the warning on main
  - Verification: `$ devops openspec check` printed `requirements[5]: Requirement text is very long (>500 characters)` for `spec/github-repository-module`
- [x] 1.2 Split the requirement with a REMOVED and ADDED delta
  - Verification: `$ openspec validate 390-split-the-long-requirement-of-github --strict` reports the change as valid
- [x] 1.3 Archive the change
  - Verification: `$ devops openspec archive 390-split-the-long-requirement-of-github` exits 0, and `$ devops openspec check` prints no warning
