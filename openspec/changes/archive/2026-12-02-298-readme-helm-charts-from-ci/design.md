# Design

## Decisions
- Read the list from `ci.yml` with `yq`. One file holds the list, so the two lists cannot differ.
- Use the bracket form `.jobs["k8s-validate"].with["helm-charts"]`. Both keys hold a hyphen, and yq reads the plain form `.jobs.k8s-validate` as a subtraction.

## Rejected alternatives
- **A glob of the chart folders**: A glob also checks a chart that `ci.yml` does not check.
- **A hand list with a check that compares the two lists**: A new chart still needs a second edit of `README.md`.
