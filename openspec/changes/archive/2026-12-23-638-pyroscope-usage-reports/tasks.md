# Tasks

## 1. Turn off the reports

- [x] 1.1 Set the flag in the values template, and name it in `helm/README.md`
  - Verification: `$ grep -n 'usage-stats.enabled: false' helm/pyroscope/values.yaml`
- [x] 1.2 Add the test case, which CI runs with helm-unittest
  - Verification: `$ grep -n 'usage-stats.enabled=false' helm/pyroscope/test-chart/tests/values_test.yaml`
