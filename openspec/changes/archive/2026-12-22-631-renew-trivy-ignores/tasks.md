# Tasks

## 1. Renew approved Trivy ignores

- [x] 1.1 Renew all 20 entries in `helm/.trivyignore.yaml` expiring `2026-12-23` (`#18`, `#16`, `#78`, `#19`, `#56`) to `2027-01-21`, recording the owner decision of `2026-12-22` where present.
  - Verification: `yamllint -c .yamllint.yaml helm/.trivyignore.yaml` and `K8s run / Validate` pass.
