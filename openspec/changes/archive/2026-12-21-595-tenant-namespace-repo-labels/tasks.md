# Tasks

## 1. Repository labels

Kind: behavior.

- [x] 1.1 Add the failing cases to the namespace and secret store test suites
  - Verification: `$ untt charts/service-tenant`
- [x] 1.2 Add the helper `service-tenant.repositoryLabels` and use it on each Namespace
  - Verification: `$ untt charts/service-tenant`

## 2. Documents

Kind: documents.

- [x] 2.1 Describe the labels in `charts/service-tenant/README.md`
  - Verification: `$ grep -n "Repository labels" charts/service-tenant/README.md`
