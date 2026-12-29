# Tasks

## 1. Set Trivy scan Job CPU limit

- [x] 1.1 Set `trivy.resources.limits.cpu: "2"` (keeping `requests.cpu: 100m`, `requests.memory: 100M`, `limits.memory: 500M`) in `helm/trivy-operator/values.yaml`.
  Verification: `$ yamllint --strict helm/trivy-operator/values.yaml`

## 2. Archive the change

- [x] 2.1 Archive the change in the last commit of the pull request.
  Verification: `$ openspec validate --all --strict`

## Workflow follow-up

- Pending a person: merge the pull request after required CI checks pass.
