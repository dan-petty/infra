# Tasks

## 1. Renew approved Trivy ignores

- [x] 1.1 Renew the 3 External Secrets Operator (`#12`) and 4 CloudNativePG (`#18`) entries in `helm/.trivyignore.yaml` to `2027-01-21`, updating each `statement` to record the owner decision of `2026-12-22`.
  - Verification: `yamllint -c .yamllint.yaml helm/.trivyignore.yaml` and `K8s run / Validate` pass.
