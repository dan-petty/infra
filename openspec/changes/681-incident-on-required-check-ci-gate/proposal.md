# Proposal

## Why

The required check `CI gate` failed on `main` at commit `39ad74b` (#681). `tests/test-service-repos.sh`
line 387 gives kubeconform the schema location of the datreeio CRDs-catalog on
`raw.githubusercontent.com`, so the check downloads the schema of the Argo CD `Application` at check
time. On 2026-12-28 that host refused that one file after 3 attempts, kubeconform reported a schema
error for each of the 4 generated Applications, and the jobs `K8s run / Repository checks` and
`CI gate` failed although no manifest is wrong. The failure reproduces in this checkout: the same 4
errors, `56 of 57 cases passed`.

## What Changes

- Add `tests/schemas/argoproj.io/application_v1alpha1.json`: the file of that name of
  datreeio/CRDs-catalog at commit `b2fda0af6c83ddb67f0f3190d0170c5daac622e6` (blob
  `e3f84ef58fa00c2a422862f53f0a6df1517d4746`), byte for byte.
- Add `tests/schemas/README.md` with the source, the commit and the steps to update the copy.
- `tests/test-service-repos.sh`: give kubeconform the schema location of this repository first and
  keep `default` after it, and correct the comment above the call.
- `tests/test-service-repos.sh`: add the case that an Application with an unknown field under `spec`
  fails kubeconform with that schema location, so a permissive or empty fixture cannot pass.
- The spec `service-repos` gains the requirements that the repository pins the Application schema,
  that the test validates each generated Application from it with no request for a schema, and that
  an Application which does not conform fails the check.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `service-repos`: the schema of the Application is pinned in the repository, the test
  `tests/test-service-repos.sh` validates each generated Application from it with no request for a
  schema, and an Application that does not conform to it fails the check.

## Impact

- Tests: `tests/test-service-repos.sh`, and the new folder `tests/schemas/`.
- Checks: the job `K8s run / Repository checks` of `.github/workflows/ci.yml` runs the test through
  `k8s-validate.yml` of dan-petty/github-workflows. The change edits no workflow.
- Dependencies: no new tool. kubeconform already runs the check.

## Feasibility

**Premise verdict:** holds

Confirmed in this checkout on 2026-12-28:

- The failure: `tests/test-service-repos.sh` exits 1 with kubeconform v0.8.0 and prints, for each of
  `example`, `minimal`, `tenant-example` and `tenant-minimal`, `failed downloading schema at
  https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/argoproj.io/application_v1alpha1.json:
  ... giving up after 3 attempt(s)`, then `Summary: 4 resources found in 4 files - Valid: 0,
  Invalid: 0, Errors: 4, Skipped: 0`, `FAIL kubeconform accepts each generated Application` and
  `56 of 57 cases passed`. The one location template is `tests/test-service-repos.sh:387`.
- The fix: with a copy of the schema at `tests/schemas/argoproj.io/application_v1alpha1.json` and the
  call `kubeconform -strict -summary -schema-location
  "$root/tests/schemas/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json" -schema-location
  default`, the same test run with `HTTPS_PROXY=http://127.0.0.1:9`, which refuses each connection,
  exits 0 and prints `Summary: 4 resources found in 4 files - Valid: 4, Invalid: 0, Errors: 0,
  Skipped: 0` and `57 of 57 cases passed`. The run made no request for a schema.
- The negative case: kubeconform v0.8.0 with that schema location exits 1 for an Application with
  `spec.bogusField: true` (`at '/spec': additional properties 'bogusField' not allowed`) and for one
  with `spec.project` a list (`at '/spec/project': got array, want string`).
- The option: the `Readme.md` of yannh/kubeconform ("Overriding schemas location") says that
  `-schema-location` takes an HTTP(s) URL or a local filesystem path, that a value which ends with
  `.json` is a Go template of the schema file name, and that kubeconform reads `HTTPS_PROXY`. It
  documents `{{.Group}}`, `{{.ResourceKind}}` and `{{.ResourceAPIVersion}}` as the variables.
- The fixture: the GitHub contents API answers for `argoproj.io/application_v1alpha1.json` of
  datreeio/CRDs-catalog at commit `b2fda0af6c83ddb67f0f3190d0170c5daac622e6` (2026-12-27) with 423308
  bytes and blob `e3f84ef58fa00c2a422862f53f0a6df1517d4746`; the copy of the test run has that
  `git hash-object`. The file is a JSON Schema of the object, with `type`, `properties`, `required`
  and `description`.
- The hooks of `.pre-commit-config.yaml`: `check-json` reads the file, `check-added-large-files`
  allows 500 kB by default and the file has 413 KiB, so no hook refuses it.
- The image: the job `K8s run / Repository checks` runs in the devtools image of the shared workflow
  at the pin of `.github/workflows/ci.yml` (`v0.28.3`), which is
  `ghcr.io/dan-petty/devtools:1.19.10`. The folder `/usr/local/share/kubeconform` arrives with
  devtools `v1.20.0`, released at 2026-12-28T03:03Z after that pin; dan-petty/github-workflows#354,
  open on 2026-12-28, moves the shared workflow to read that folder. The change therefore keeps the
  schema in this repository, and the check works as it stands in the image of the current pin.
- The tools of the test, kustomize, yq, helm and kubeconform, ran here; the two offline runs above
  need no cluster and no other repository.

## Existing Tool Considered

kubeconform runs this check today and takes a local path in `-schema-location`, and the check
already names the schema it needs. The change adopts no new tool or library: the repository cost is
one pinned JSON file and a few lines of the existing test, with no program to build, keep or fix. The
change deletes no internal code.
