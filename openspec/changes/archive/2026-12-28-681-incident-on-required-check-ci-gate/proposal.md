# Proposal

## Why

The required check `CI gate` failed on `main` at commit `39ad74b` (#681). `tests/test-service-repos.sh`
line 387 gives kubeconform the schema location of the datreeio CRDs-catalog on
`raw.githubusercontent.com`, so the check downloads the schema of the Argo CD `Application` at check
time. On 2026-12-28 that host refused that one file after 3 attempts, kubeconform reported a schema
error for each of the 4 generated Applications, and the jobs `K8s run / Repository checks` and
`CI gate` failed although no manifest is wrong. The failure reproduces in this checkout: the same 4
errors, `56 of 57 cases passed`.

The fix on the data side is in dan-petty/devtools#602, which puts the schemas in
`/usr/local/share/kubeconform` of the devtools image from release 1.20.0, and in
dan-petty/github-workflows#354, which pins that image and reads the folder. This issue waits for
their release, because the test runs in the image of that workflow.

## What Changes

- `tests/test-service-repos.sh`: give kubeconform the one schema location
  `/usr/local/share/kubeconform/crds/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json` of
  the devtools image, and delete `-schema-location default`. Correct the comment above the call: the
  schema of the `Application` comes from the image, and the call names no schema on the network.
- `tests/test-service-repos.sh`: add the case that an Application with an unknown field under `spec`
  fails kubeconform with that location, so an empty or permissive schema cannot pass.
- The spec `service-repos` gains the requirements that the test validates each generated Application
  from the folder of the devtools image with no schema location on the network, and that an
  Application which does not conform fails the check.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `service-repos`: the test `tests/test-service-repos.sh` validates each generated Application from
  the schema in `/usr/local/share/kubeconform` of the devtools image, names no schema location on
  the network, and fails an Application that does not conform to the schema.

## Impact

- Tests: `tests/test-service-repos.sh`. No file is added.
- Checks: the job `K8s run / Repository checks` of `.github/workflows/ci.yml` runs the test through
  `k8s-validate.yml` of dan-petty/github-workflows. The change edits no workflow.
- Dependencies: the devtools image from release 1.20.0, which holds `/usr/local/share/kubeconform`
  (#602), and the release of dan-petty/github-workflows that pins it (#354). kubeconform already
  runs the check, so the change adds no tool.

## Feasibility

**Premise verdict:** holds

- The failure: `tests/test-service-repos.sh` exits 1 with kubeconform v0.8.0 and prints, for each of
  `example`, `minimal`, `tenant-example` and `tenant-minimal`, `failed downloading schema at
  https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/argoproj.io/application_v1alpha1.json:
  ... giving up after 3 attempt(s)`, then `Summary: 4 resources found in 4 files - Valid: 0,
  Invalid: 0, Errors: 4, Skipped: 0`, `FAIL kubeconform accepts each generated Application` and
  `56 of 57 cases passed`. The two schema locations are `tests/test-service-repos.sh:387-388`.
- The location: dan-petty/devtools#602 puts the schema of each kind at
  `/usr/local/share/kubeconform/crds/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json` in
  release 1.20.0, and dan-petty/github-workflows#354 pins that image and reads the folder. The
  comment of the issue gives the one location of the call and the deletion of
  `-schema-location default`.
- The option: the `Readme.md` of yannh/kubeconform ("Overriding schemas location") says that
  `-schema-location` takes an HTTP(s) URL or a local filesystem path, that a value which ends with
  `.json` is a Go template of the schema file name, and that kubeconform reads `HTTPS_PROXY`. It
  documents `{{.Group}}`, `{{.ResourceKind}}` and `{{.ResourceAPIVersion}}` as the variables.
- The negative case: kubeconform v0.8.0 with a local schema location exits 1 for an Application
  with `spec.bogusField: true` (`at '/spec': additional properties 'bogusField' not allowed`) and
  for one with `spec.project` a list (`at '/spec/project': got array, want string`).
- The pin: `.github/workflows/ci.yml` at `39ad74b` calls the reusable workflows of
  dan-petty/github-workflows at `v0.28.2`, whose devtools image predates release 1.20.0. The folder
  `/usr/local/share/kubeconform` is not in this checkout, so the run of the changed test waits for
  the release of #602 and #354 and the pin move of `ci.yml`.
- The tools of the test, kustomize, yq, helm and kubeconform, run in this checkout. The full test
  run needs the devtools image that holds the folder.

## Existing Tool Considered

kubeconform runs this check today and takes a local path in `-schema-location`, and the devtools
image now holds the schema it needs. The change adopts no new tool or library: the repository cost
is a few lines of the existing test, with no fixture and no program to build, keep or fix. The
change deletes no internal code.
