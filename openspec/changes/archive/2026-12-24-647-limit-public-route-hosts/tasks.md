# Tasks

## 1. Public routes of a tenant

Kind: behavior.

- [x] 1.1 Add the failing cases to the namespace and guard test suites
  - Verification: `$ untt charts/service-tenant`
- [x] 1.2 Add `publicRoutes.hostnames` to the schema, and the label and the annotation to the Namespace
  - Verification: `$ untt charts/service-tenant`

## 2. Admission policy

Kind: behavior.

- [x] 2.1 Add the failing cases that compare the chart, the Gateway and the policy
  - Verification: `$ tests/test-agentgateway-bases.sh`
- [x] 2.2 Add the component `tenant-public-route-hosts` and its test overlay, and give the overlay to CI
  - Verification: `$ tests/test-agentgateway-bases.sh`
- [x] 2.3 Compare the rule with a server-side dry run for a listed host and for another host on a local
  API server
  - Verification: `$ kustomize build k8s/tests/tenant-public-route-hosts`

## 3. Documents

Kind: documents.

- [x] 3.1 Describe the key, the policy and the way to close the routes
  - Verification: `$ grep -n "Public routes" charts/service-tenant/README.md`

## Workflow follow-up

- The consumer adds the component before a services entry sets `publicRoutes`.
