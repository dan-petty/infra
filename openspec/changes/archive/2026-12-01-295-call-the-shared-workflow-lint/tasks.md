# Tasks

## 1. The call of the shared lint

Kind: other.

- [x] 1.1 Add the job `workflows` to `.github/workflows/ci.yml` and to `needs` of the job `gate`. Delete the jobs `actions`, `shell` and `k8s`, the zizmor step of the job `yaml`, and the path filters `actions` and `shell`
  - Verification: `mise exec -- actionlint` and `.venv/bin/zizmor --offline .github/` exit 0 with no finding, and `.venv/bin/yamllint --strict .` exits 0
- [x] 1.2 Name in `allowed-skips` of the job `gate` each needed job that has a condition, and no other job
  - Verification: in `ci.yml`, the needed jobs with no `if` are `private-data` and `workflows`, and `allowed-skips` names each other needed job
- [x] 1.3 Run the commands of `lint.yml` of `v0.4.1` on the tree
  - Verification: in a clone of that tag, `mise install --locked actionlint shellcheck zizmor`. With these tools on `PATH`, in the root of infra, `actionlint -ignore 'label "ubuntu-26.04" is unknown'`, `git ls-files -z '*.sh' | xargs -0 -r shellcheck` and `zizmor --offline .github/` exit 0

## 2. The documents

Kind: other.

- [x] 2.1 Describe the call and the gate in README.md, and give the job `k8s-validate` its name in each document that named the job `K8s`
  - Verification: `git grep -nE 'K8s job|(job|check) .(k8s|K8s).( |,|$)' -- . ':!openspec' ':!CHANGELOG.md'` prints nothing

## Live checks

- On a pull request, `Workflows / Lint` succeeds, `CI gate` succeeds, and no check `K8s`, `actionlint` or `shellcheck` reports.
- A scratch commit with a `shellcheck` finding makes `Workflows / Lint` and `CI gate` fail. A later commit reverts the scratch file.
