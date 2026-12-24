# Tasks

## 1. The shared guard

Kind: workflows.

- [x] 1.1 Update the template to `v0.25.0` with no `gitleaks_config` and with `private_data_workflow: false`
  - Verification: `$ actionlint && zizmor --offline .github/`
- [x] 1.2 Delete the copy of the guard and its test, and take the shared hook
  - Verification: `$ ../github-workflows/scripts/private-data-scan.sh dir .`

## 2. The file checks of the template

Kind: workflows.

- [x] 2.1 Add the file checks of the template to `.pre-commit-config.yaml`
  - Verification: `$ pre-commit run --all-files`

## 3. Documents

Kind: documents.

- [x] 3.1 Point the README and the two specs at the shared guard
  - Verification: `$ ! git grep -nE '(^|[^/])(scripts|tests)/(test-)?private-data-scan' -- README.md openspec/specs`
