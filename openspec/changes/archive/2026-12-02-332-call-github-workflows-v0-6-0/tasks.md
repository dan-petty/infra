# Tasks

## 1. Workflows

Kind: workflows.

- [x] 1.1 Call the library workflows from `ci.yml` and move `pr-title-caller.yml` and `release-caller.yml` to v0.6.0
  - Verification: `$ podman run --rm -v "$PWD":/w -w /w ghcr.io/dan-petty/devtools:1.7.0 sh -c "actionlint && zizmor --offline .github/"`
- [x] 1.2 Write the job `CI gate` with a shell step
  - Verification: `$ podman run --rm -v "$PWD":/w -w /w ghcr.io/dan-petty/devtools:1.7.0 actionlint`

## 2. Deletions

Kind: deletion.

- [x] 2.1 Delete `mise.toml`, `mise.lock`, `pyproject.toml`, `uv.lock`, `tests/test-trivyignore.sh`, `tests/renovate/` and `.github/actionlint.yaml`
  - Verification: `$ git ls-files mise.toml mise.lock pyproject.toml uv.lock tests/test-trivyignore.sh tests/renovate .github/actionlint.yaml | wc -l`
- [x] 2.2 Cut the Renovate run and the config validator out of `tests/test-renovate-presets.sh`, and the rules of `.github/renovate.json` that read its npm pin
  - Verification: `$ podman run --rm -v "$PWD":/w -w /w ghcr.io/dan-petty/devtools:1.7.0 tests/test-renovate-presets.sh`

## 3. Documents

Kind: documents.

- [x] 3.1 Replace the text about `mise exec`, `mise install` and `uv sync` in `README.md`, `AGENTS.md`, `ansible/README.md`, `renovate/README.md`, `.pre-commit-config.yaml` and the test headers
  - Verification: `$ git grep -n -E 'mise (exec|install)|uv (sync|lock)' -- . ':!openspec' ':!CHANGELOG.md' | wc -l`
- [x] 3.2 Drop the scenarios that ran a deleted check from the specs `ci-check-names`, `renovate-copier`, `renovate-titles` and `renovate-schedule`, and the `mise exec` prefix of the commands in `pr-title-scopes` and `k8s-browser-base`
  - Verification: `$ git grep -n -E 'mise exec|dry-run=lookup' -- openspec/specs | wc -l`
