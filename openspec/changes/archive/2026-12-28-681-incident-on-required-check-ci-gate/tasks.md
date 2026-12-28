# Tasks

## 1. The kubeconform call of the service-repos test

Kind: other (checks). Reads: `tests/test-service-repos.sh`. Changes: `tests/test-service-repos.sh`.

- [x] 1.1 In `tests/test-service-repos.sh` at the kubeconform call, give kubeconform the one schema location `/usr/local/share/kubeconform/crds/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json`, delete `-schema-location default`, and correct the comment above the call: the schema of the `Application` comes from the devtools image, and the call names no schema on the network
  - Verification: in a devtools image from release 1.20.0, which holds `/usr/local/share/kubeconform`, `podman run --rm -v "$PWD":/w -w /w ghcr.io/dan-petty/devtools:<tag> tests/test-service-repos.sh` exits 0, prints `Summary: 4 resources found in 4 files - Valid: 4, Invalid: 0, Errors: 0, Skipped: 0` and `57 of 57 cases passed`, and reports no schema download
- [x] 1.2 Add the case that the check still refuses an invalid Application: write one generated Application of `$work/applications` with an unknown field under `spec` into `$work/bad-application`, and pass when kubeconform with the same options exits non-zero
  - Verification: `podman run --rm -e HTTPS_PROXY=http://127.0.0.1:9 -v "$PWD":/w -w /w ghcr.io/dan-petty/devtools:<tag> tests/test-service-repos.sh` exits 0, prints `58 of 58 cases passed` and reports no schema download, and the new case prints `ok`
- [x] 1.3 Check that no test of the repository names a schema on `raw.githubusercontent.com`
  - Verification: `$ git grep raw.githubusercontent.com -- tests` prints nothing

## Workflow follow-up

- #681 waits for the release of dan-petty/devtools#602 (devtools 1.20.0, which holds `/usr/local/share/kubeconform`) and of dan-petty/github-workflows#354 (the shared workflow pins that image and reads the folder). Until the pin of `.github/workflows/ci.yml` names that release, the image does not hold the folder.
- Pending an agent: after the pin of `.github/workflows/ci.yml` names the release, run `tests/test-service-repos.sh` in that devtools image on the merged tree, and post in one comment that it exits 0 with `58 of 58 cases passed` and `Summary: 4 resources found in 4 files - Valid: 4, Invalid: 0, Errors: 0, Skipped: 0`.
- Pending an agent: in that image run `HTTPS_PROXY=http://127.0.0.1:9 tests/test-service-repos.sh` and post in that comment that it exits 0 with `58 of 58 cases passed` and reports no schema download.
- Pending an agent: read the conclusion of the required check `CI gate` of the next run of `ci.yml` on `main` (the job `K8s run / Repository checks` and its step `Run the checks of the repository`) and post that both conclude `success`.
