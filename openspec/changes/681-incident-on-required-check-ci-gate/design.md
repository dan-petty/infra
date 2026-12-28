# Design

## Context

See proposal.md - Why. `tests/test-service-repos.sh` renders the two ApplicationSets with
`helm template` for each entry of `k8s/tests/service-repos/services/`, writes the 4 generated
Applications into `$work/applications` (`minimal`, `tenant-minimal`, `example`, `tenant-example`), and
calls kubeconform once on that folder (`tests/test-service-repos.sh:385-393`). The call is the only
place of the test that reaches the network, and its one location template names the
datreeio CRDs-catalog on `raw.githubusercontent.com`.

The job `K8s run / Repository checks` runs the test in the devtools image of
`k8s-validate.yml` of dan-petty/github-workflows at the pin of `.github/workflows/ci.yml`, which is
`ghcr.io/dan-petty/devtools:1.19.10`.

## Goals / Non-Goals

**Goals:**

- The test validates each generated Application with no network request.
- An Application that does not conform to the schema still fails the test.

**Non-Goals:**

- Change the jobs `K8s run / Validate` and `Repository checks`, or `scripts/k8s-validate.sh`, which
  belong to dan-petty/github-workflows.
- Change the base `k8s/bases/service-repos`, the chart `charts/service-tenant` or the test overlay.
- Update the schema automatically on an Argo CD release.

## Decisions

- **Keep the schema in this repository, not in the devtools image.** The shared image carries
  `/usr/local/share/kubeconform` only from devtools `v1.20.0`, and the image of the pin
  `v0.28.3` is `ghcr.io/dan-petty/devtools:1.19.10`. A call that names that folder and no other
  location fails in that image at each run, so the check would stay red until a release of
  dan-petty/github-workflows moves the image and the pin of `ci.yml` moves with it. A fixture in
  this repository works in the image of the current pin and needs no other repository. Rejected: the
  folder in the image (fails in the image of the current pin).
- **Keep `-schema-location default` after the location of this repository.** kubeconform looks for a
  schema in each location in order and stops at the first match, so the 4 Applications resolve from
  the repository and no request leaves the machine. The `default` location stays for a kind that a
  later case renders beside an Application. Rejected: the repository location alone, which gains
  nothing while the folder holds one kind and turns any other kind that a later case renders into an
  error with no schema.
- **Anchor the location template at `$root`.** kubeconform opens a location that ends with `.json` as
  a filesystem path with the template variables filled, and a relative path is resolved from the
  directory the test is run from. The script already computes `$root` for each other file it reads.
- **Pin one file of the catalog and record its commit.** `git hash-object` of the copy equals the blob
  sha that the GitHub contents API of datreeio/CRDs-catalog reports at commit
  `b2fda0af6c83ddb67f0f3190d0170c5daac622e6`, so a reviewer reads the provenance, and
  `tests/schemas/README.md` names the file and the steps to move the pin. No Renovate manager reads
  the folder, so the copy moves by hand.
- **Add a negative case with the same options.** The positive case reads only the exit status of
  kubeconform, so a fixture replaced by a permissive schema would pass it. The case writes one
  generated Application with `spec.bogusField: true` into `$work/bad-application`, runs the same
  kubeconform call on that folder, and passes when the call exits non-zero. `-strict` refuses the
  unknown property (`at '/spec': additional properties 'bogusField' not allowed`), so the case
  proves that the fixture still describes the CRD.
- **Read no output of kubeconform.** Each case keeps the shape of the existing one: the exit status
  decides `pass` or `fail`, and the tool prints its own lines to the log. No parser is added.

## Risks / Trade-offs

- [The copy goes stale: Argo CD adds a field to the `Application` CRD and a correct manifest fails
  `-strict`] → `tests/schemas/README.md` names the source and the commit; an update replaces the one
  file. The `-strict` failure names the unknown field, so the log shows the cause.
- [The repository and the shared image hold different copies of the schema] → this test reads only
  the copy of this repository, and the image's copy serves `scripts/k8s-validate.sh` on its own
  renders. When the pin of `ci.yml` names a workflow whose image holds the folder, a later change can
  point the test there and delete the fixture.
- [The file grows past 500 kB and `check-added-large-files` refuses the commit] → the hook runs at
  commit time and prints the size; the change then raises the limit for that one path.
- [A kind other than `Application` enters `$work/applications`] → it resolves through the `default`
  location, as it does today, so the network returns for that case only.

## Open Questions

- Whether a later change replaces the fixture with the folder of the devtools image once the pin of
  `.github/workflows/ci.yml` names a release whose image holds `/usr/local/share/kubeconform`. The
  answer changes no file of this change.
