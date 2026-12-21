# Tasks

## 1. Listener sizes

Kind: values.

- [x] 1.1 Set the request and the limit of the listener
  - Verification: `$ helm template gha-runner-scale-set oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set --values helm/gha-runner-scale-set/values.yaml --set githubConfigUrl=https://github.com/example/example --set githubConfigSecret=example --set controllerServiceAccount.name=example --set controllerServiceAccount.namespace=example`
