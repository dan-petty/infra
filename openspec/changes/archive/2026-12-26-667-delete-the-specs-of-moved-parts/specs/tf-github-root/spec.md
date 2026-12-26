## REMOVED Requirements

### Requirement: The OpenTofu root of the owner account
**Reason**: The root `tf/github/dan-petty`, `tests/test-tf-github-root.sh` and `tests/test-tf-github-resources.sh` do not exist in infra (#477).
**Migration**: None. dan-petty/homelab holds the root, its specification and its checks.

### Requirement: The documentation names the new folder
**Reason**: The root `tf/github/dan-petty`, `tests/test-tf-github-root.sh` and `tests/test-tf-github-resources.sh` do not exist in infra (#477).
**Migration**: None. dan-petty/homelab holds the root, its specification and its checks.

### Requirement: The guard against direct secret resources
**Reason**: `tests/test-tf-github-resources.sh` does not exist in infra (#477).
**Migration**: The requirement "No secret and no webhook" of `github-repository-module` covers the module. `scripts/test-tf.sh` of dan-petty/homelab checks the roots.

### Requirement: An unknown key of an entry fails the plan
**Reason**: The root `tf/github/dan-petty`, `tests/test-tf-github-root.sh` and `tests/test-tf-github-resources.sh` do not exist in infra (#477).
**Migration**: None. dan-petty/homelab holds the root, its specification and its checks.

### Requirement: No workflow holds the cluster or the settings token
**Reason**: The root `tf/github/dan-petty`, `tests/test-tf-github-root.sh` and `tests/test-tf-github-resources.sh` do not exist in infra (#477).
**Migration**: None. dan-petty/homelab holds the root, its specification and its checks.

### Requirement: Import blocks bring each entry into the state
**Reason**: The root `tf/github/dan-petty`, `tests/test-tf-github-root.sh` and `tests/test-tf-github-resources.sh` do not exist in infra (#477).
**Migration**: None. dan-petty/homelab holds the root, its specification and its checks.

### Requirement: Release imports follow an entry with a release
**Reason**: The root `tf/github/dan-petty`, `tests/test-tf-github-root.sh` and `tests/test-tf-github-resources.sh` do not exist in infra (#477).
**Migration**: None. dan-petty/homelab holds the root, its specification and its checks.

### Requirement: The file of the entries holds each public repository
**Reason**: The root `tf/github/dan-petty`, `tests/test-tf-github-root.sh` and `tests/test-tf-github-resources.sh` do not exist in infra (#477).
**Migration**: None. dan-petty/homelab holds the root, its specification and its checks.

### Requirement: Pages, github-pages and collaborator imports follow an entry
**Reason**: The root `tf/github/dan-petty`, `tests/test-tf-github-root.sh` and `tests/test-tf-github-resources.sh` do not exist in infra (#477).
**Migration**: None. dan-petty/homelab holds the root, its specification and its checks.

### Requirement: Active quality rules are verified on devops-cli main
**Reason**: The root `tf/github/dan-petty`, `tests/test-tf-github-root.sh` and `tests/test-tf-github-resources.sh` do not exist in infra (#477).
**Migration**: None. dan-petty/homelab holds the root, its specification and its checks.
