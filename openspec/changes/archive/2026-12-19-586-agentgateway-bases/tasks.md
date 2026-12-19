# Tasks

## 1. agentgateway bases

- [x] 1.1 Add the check of the bases
  - Verification: `$ tests/test-agentgateway-bases.sh`
- [x] 1.2 Add the bases, the admission policy and the chart values
  - Verification: `$ tests/test-agentgateway-bases.sh`
- [x] 1.3 Allow `HTTPRoute` in the AppProject of the tenant chart
  - Verification: `$ helm unittest charts/service-tenant`
