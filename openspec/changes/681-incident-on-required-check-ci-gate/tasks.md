# Tasks

## 1. The pinned Application schema

Kind: data. Changes: `tests/schemas/argoproj.io/application_v1alpha1.json`, `tests/schemas/README.md`.

- [ ] 1.1 Write the file `tests/schemas/argoproj.io/application_v1alpha1.json` as the file `argoproj.io/application_v1alpha1.json` of datreeio/CRDs-catalog at commit `b2fda0af6c83ddb67f0f3190d0170c5daac622e6`, byte for byte, read from the GitHub contents API of that commit (`Accept: application/vnd.github.raw`, `?ref=b2fda0af6c83ddb67f0f3190d0170c5daac622e6`)
  - Verification: `$ git hash-object tests/schemas/argoproj.io/application_v1alpha1.json` prints `e3f84ef58fa00c2a422862f53f0a6df1517d4746`
- [ ] 1.2 Add `tests/schemas/README.md`: the file, its source repository and path, the commit and the blob sha, why the copy is here, and the steps to move the pin to a newer catalog commit
  - Verification: `$ pre-commit run --files tests/schemas/README.md` exits 0, and `$ grep -F 'b2fda0af6c83ddb67f0f3190d0170c5daac622e6' tests/schemas/README.md` prints one line

## 2. The kubeconform call of the service-repos test

Kind: other (checks). Changes: `tests/test-service-repos.sh`.

- [ ] 2.1 Replace the location template at `tests/test-service-repos.sh:387` with `"$root/tests/schemas/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json"` before `-schema-location default`, and correct the comment above the call: the schema of the `Application` comes from this repository, and `default` stays after it for any other kind
  - Verification: `$ HTTPS_PROXY=http://127.0.0.1:9 tests/test-service-repos.sh` exits 0, prints `Summary: 4 resources found in 4 files - Valid: 4, Invalid: 0, Errors: 0, Skipped: 0` and `57 of 57 cases passed`, and reports no schema download
- [ ] 2.2 Add the case that the check still refuses an invalid Application: write one generated Application of `$work/applications` with an unknown field under `spec` into `$work/bad-application`, and pass when kubeconform with the same options exits non-zero
  - Verification: `$ HTTPS_PROXY=http://127.0.0.1:9 tests/test-service-repos.sh` exits 0 and prints `58 of 58 cases passed`; the new case prints `ok` for that Application
- [ ] 2.3 Check that no test of the repository names a schema on `raw.githubusercontent.com`
  - Verification: `$ git grep raw.githubusercontent.com -- tests` prints nothing

## Workflow follow-up

- Pending an agent: run `tests/test-service-repos.sh` on the merged tree and post in one comment that it exits 0 with `58 of 58 cases passed` and `Summary: 4 resources found in 4 files - Valid: 4, Invalid: 0, Errors: 0, Skipped: 0`.
- Pending an agent: run `HTTPS_PROXY=http://127.0.0.1:9 tests/test-service-repos.sh` on the merged tree and post in that comment that it exits 0 with `58 of 58 cases passed` and reports no schema download.
- Pending an agent: read the conclusion of the required check `CI gate` of the next run of `ci.yml` on `main` (the job `K8s run / Repository checks` and its step `Run the checks of the repository`) and post that both conclude `success`.
