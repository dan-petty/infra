# Proposal

## Why

A pause of automated sync of a generated Application does not hold. The ApplicationSet `service-workloads` writes each field of its template back, and its `ignoreApplicationDifferences` covers only `/spec/source/kustomize/images`. A person set `spec.syncPolicy.automated.enabled: false` on one Application of a consumer, and the set turned it on again in about 30 seconds (#236).

## What Changes

- Add `/spec/syncPolicy/automated/enabled` to the `jsonPointers` of `ignoreApplicationDifferences` of `service-workloads` in `k8s/bases/service-repos/applicationsets.yaml`, and extend the comment above it.
- Add a case to `tests/test-service-repos.sh` that asserts the pointer in the ignore list of `service-workloads`. The case runs for the base, not only for an entry with images.
- Add one sentence to the `service-workloads` bullet of `docs/service-repos.md`: a pause stays until a person turns automated sync on again.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `service-repos`: Pause of automated sync of a generated Application

## Impact

- Code: `k8s/bases/service-repos/applicationsets.yaml`
- Documents: `docs/service-repos.md`

## Feasibility

The Argo CD ApplicationSet controller supports `ignoreApplicationDifferences` with `jsonPointers` (https://argo-cd.readthedocs.io/en/stable/operator-manual/applicationset/Controlling-Resource-Modification/). The base already uses it for `/spec/source/kustomize/images`. After the change, `kustomize build k8s/bases/service-repos` shows both pointers, and `mise exec -- tests/test-service-repos.sh` passes with all cases.

## Existing Tool Considered

argoproj/argo-cd (https://github.com/argoproj/argo-cd, Apache-2.0, maintained) covers the need with its `ignoreApplicationDifferences` option. The change builds no code and deletes no internal code. It names the pointer, adds one check case and adds one sentence.
