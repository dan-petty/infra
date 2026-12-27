# Tasks

## 1. The collections from git

Kind: workflows. Changes: `collections/requirements.yml`, `.github/workflows/ci.yml`.

- [x] 1.1 Name the git repository and the release tag of each dependency
  - Verification: `$ HOME="$(mktemp -d)" ansible-galaxy collection install --force-with-deps -r collections/requirements.yml --server http://192.0.2.1:9/`
- [x] 1.2 Install the file before `ansible-lint` runs, and run the job when the file changes
  - Verification: `$ actionlint && zizmor --offline .github/`

## 2. The updates of the collections

Kind: data. Changes: `.github/renovate.json`.

- [x] 2.1 Give the lookup the name of each repository, and group the file with `ansible/galaxy.yml`
  - Verification: `$ npx --yes --package renovate@45.53.0 -- renovate-config-validator --strict .github/renovate.json`

## 3. The documents

Kind: documents. Changes: `README.md`, `ansible/README.md`.

- [x] 3.1 Name the file and its install
  - Verification: `$ grep -F 'collections/requirements.yml' README.md ansible/README.md`
