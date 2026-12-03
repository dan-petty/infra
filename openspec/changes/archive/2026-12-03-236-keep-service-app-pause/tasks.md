# Tasks

## 1. Hold the pause of automated sync

Kind: other. Reads: `k8s/bases/service-repos/applicationsets.yaml`, `docs/service-repos.md`. Changes: `tests/test-service-repos.sh`, `k8s/bases/service-repos/applicationsets.yaml`, `docs/service-repos.md`.

- [x] 1.1 First, in `tests/test-service-repos.sh`, add a case that asserts the pointer `/spec/syncPolicy/automated/enabled` in `spec.ignoreApplicationDifferences` of `service-workloads`, and run `mise exec -- tests/test-service-repos.sh` to see that the case fails. Then add the pointer to `jsonPointers` in `k8s/bases/service-repos/applicationsets.yaml`, and run this check by hand: `mise exec -- tests/test-service-repos.sh` passes every case, and `kustomize build k8s/bases/service-repos` shows both pointers in the ignore list of `service-workloads`. The job `K8s templates` of `.github/workflows/ci.yml` runs the same test.
- [x] 1.2 Add one sentence to the `service-workloads` bullet of `docs/service-repos.md`, and run this check by hand: read the bullet, which names `/spec/syncPolicy/automated/enabled` and says that a pause stays until a person turns automated sync on again.

## Criteria

- Pending a person: A paused generated Application of `service-workloads` stays paused after the release that holds the base. Only the Argo CD controller of the cluster writes the field back, and the implementation pod has no cluster token.
