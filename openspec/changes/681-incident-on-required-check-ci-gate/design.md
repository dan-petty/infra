# Design

## Context

See proposal.md - Why. `tests/test-service-repos.sh` renders the two ApplicationSets with
`helm template` for each entry of `k8s/tests/service-repos/services/`, writes the 4 generated
Applications into `$work/applications` (`minimal`, `tenant-minimal`, `example`, `tenant-example`), and
calls kubeconform once on that folder (`tests/test-service-repos.sh:385-393`). The call is the only
place of the test that reaches the network: it gives kubeconform `-schema-location default` and a
location template that names the datreeio CRDs-catalog on `raw.githubusercontent.com`.

The job `K8s run / Repository checks` runs the test in the devtools image of
`k8s-validate.yml` of dan-petty/github-workflows at the pin of `.github/workflows/ci.yml`, which is
`v0.28.2`. dan-petty/devtools#602 puts the schemas in `/usr/local/share/kubeconform` in release
1.20.0, and dan-petty/github-workflows#354 pins that image and reads the folder.

## Goals / Non-Goals

**Goals:**

- The test validates each generated Application with the schema in the devtools image.
- The call names no schema location on the network.
- An Application that does not conform to the schema still fails the test.

**Non-Goals:**

- Add a copy of the schema to this repository.
- Change the jobs `K8s run / Validate` and `Repository checks`, or `scripts/k8s-validate.sh`, which
  belong to dan-petty/github-workflows.
- Change the base `k8s/bases/service-repos`, the chart `charts/service-tenant` or the test overlay.

## Decisions

- **Read the schema from the folder in the devtools image.** Give kubeconform the one location
  `/usr/local/share/kubeconform/crds/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json`.
  The test renders only objects of the kind `Application`, and the devtools image holds the schema
  of that kind in the folder. Rejected: a pinned copy of the schema in this repository, which
  duplicates the copy of the image and must move by hand on each Argo CD release.
- **Delete `-schema-location default`.** `default` names the schema catalog on the network and
  kubeconform falls back to it when a file is missing from the folder. A refusal of that host then
  fails the check again, as in #681. Rejected: keeping `default` after the folder location, which
  leaves a schema location on the network in the call.
- **Wait for the release that holds the folder.** The image of the pin `v0.28.2` of
  `.github/workflows/ci.yml` does not hold `/usr/local/share/kubeconform`; that folder arrives with
  devtools release 1.20.0 (#602), and the shared workflow (#354) pins that image. The task
  verification runs in that image after the pin of `ci.yml` names the release of the shared
  workflow.
- **Add a negative case with the same options.** The positive case reads only the exit status of
  kubeconform, so a schema that accepts each object would pass it. The case writes one generated
  Application with `spec.bogusField: true` into `$work/bad-application`, runs the same kubeconform
  call on that folder, and passes when the call exits non-zero. `-strict` refuses the unknown
  property (`at '/spec': additional properties 'bogusField' not allowed`), so the case proves that
  the schema in the image still describes the CRD.
- **Read no output of kubeconform.** Each case keeps the shape of the existing one: the exit status
  decides `pass` or `fail`, and the tool prints its own lines to the log. No parser is added.

## Risks / Trade-offs

- [The image of the pin of `ci.yml` does not hold the folder yet] → the change waits for the
  release of dan-petty/devtools#602 and dan-petty/github-workflows#354, and Renovate moves the pin
  of `ci.yml`.
- [The folder of the image does not hold the file, or kubeconform resolves another path] →
  kubeconform reports the missing schema and exits non-zero, and the task verification names the
  image it ran in.
- [A kind other than `Application` enters `$work/applications`] → the call has no other schema
  location, so kubeconform reports the missing schema and the case that adds the kind also adds its
  schema to the folder of the image.

## Open Questions

- None.
