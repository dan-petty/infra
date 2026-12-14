# Tasks

## 1. Update template to `v0.19.0` with `gitleaks_config`

Kind: workflows. Changes: `.copier-answers.yml`, `.github/workflows/labels.yml`, `.github/workflows/pr-title.yml`, `.github/workflows/pre-commit.yml`, `.github/workflows/private-data.yml`, `.github/workflows/release.yml`.

- [x] 1.1 Run `copier update --vcs-ref v0.19.0 --skip-answered --defaults --data gitleaks_config=.gitleaks.toml` and verify workflow linters and private-data scan pass.
  - Verification: `$ actionlint && zizmor --offline .github/ && git ls-files -z '*.yaml' '*.yml' | xargs -0 -r yamllint --strict && scripts/private-data-scan.sh dir .` exits 0
