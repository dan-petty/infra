# Tasks

## 1. Drop the chart version from the headers of the values templates

Kind: docs. Reads: `helm/*/values.yaml`. Changes: the eleven `helm/<chart>/values.yaml` files of the proposal.

- [x] 1.1 Remove ` (<version>)` from line 2 of each of the eleven files. Change no other line.
  - Verification: run from the repository root: `grep -H -n -E '^# Chart: ' helm/*/values.yaml | grep -c '('`. It prints `0`, and `git diff -U0 -- helm/ | grep -E '^[+-][^+-]' | grep -v -E '^[+-]#'` prints no line.
