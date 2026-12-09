# Tasks

## 1. Set the answers and take the render of the template

Kind: manifests. Reads: `.copier-answers.yml`, `.github/labels.yml`, `.github/workflows/pr-title.yml`, `github/repository.yaml`, `copier.yml` of dan-petty/github-workflows at v0.11.0. Changes: `.copier-answers.yml`, `.github/CODEOWNERS`, `.github/labels.yml`, `.github/workflows/pr-title.yml`, `.github/workflows/release.yml`, `github/repository.yaml`.

- [ ] 1.1 On a clean tree at the root of the clone, run `$ copier update --vcs-ref v0.11.0 --defaults --data 'required_checks=CI gate' --data 'scope_descriptions={"ci": "GitHub Actions workflows, pre-commit hooks, CI gates, and runners", "deps": "Dependency pins, upgrades and the supply chain", "ansible": "Ansible roles and playbook templates", "argocd": "Argo CD ApplicationSet and AppProject templates", "helm": "Helm charts, templates, and chart tests", "infra": "Container images, DevContainers, and infrastructure tooling", "k8s": "Kubernetes bases, components and Kustomize templates", "security": "Security checks, Trivy findings and credential protection", "templates": "The shared templates of infra and their checks", "terraform": "OpenTofu roots and modules, the long form of scope/tf", "tf": "OpenTofu modules", "tools": "Tool installation and pre-commit tools"}'`. Copier prints `Updating to template version 0.11.0` and writes `_commit: v0.11.0`, `required_checks: CI gate`, the 12 descriptions of `scope_descriptions` (the 10 scopes of the answer plus `ci` and `deps`, each word for word as `.github/labels.yml` of `main` holds it) and the pin `9472b541df86d5969c357a510dbca9cc9a89da30 # v0.11.0` of the two callers. It leaves the two conflicted paths `.github/labels.yml` and `github/repository.yaml`; another path in `git status --porcelain` stops the work, and the agent comments it. The answer `scopes`, `code_owner`, `extra_labels`, `release_flow` and `release_type` stay as they are.
  - Verification: `$ yq -r '._commit' .copier-answers.yml` prints `v0.11.0`
  - Verification: `$ yq -r '.required_checks' .copier-answers.yml` prints `CI gate`
  - Verification: `$ yq -r '.scope_descriptions | length' .copier-answers.yml` prints `12`
  - Verification: `$ yq -r '.scope_descriptions.ci' .copier-answers.yml` prints `GitHub Actions workflows, pre-commit hooks, CI gates, and runners`
  - Verification: `$ grep -c 'pr-title.yml@9472b541df86d5969c357a510dbca9cc9a89da30 # v0.11.0' .github/workflows/pr-title.yml` prints `1`, and `$ grep -c 'release.yml@9472b541df86d5969c357a510dbca9cc9a89da30 # v0.11.0' .github/workflows/release.yml` prints `1`

- [ ] 1.2 Resolve the two conflicts with the side `after updating`, which is the render of the template: run `$ git checkout --theirs -- .github/labels.yml github/repository.yaml` and then `$ git add .github/labels.yml github/repository.yaml`. The result holds the header comment of the template in both files, the 13 labels `scope/ci`, `scope/deps`, `scope/docs` and the 10 scopes of the answer (each with the color `DCDCD6`), the 2 labels `autorelease: pending` and `autorelease: tagged`, and the required checks `CI gate` and `PR title / Semantic PR title`. No label `type/*`, `priority/*`, `status/*`, `release`, `needs-split`, `source/*` or `budget/*` stays, and the comment of `github/repository.yaml` names `.github/workflows/release.yml`, not `release-caller.yml`.
  - Verification: `$ git grep -n -e '<<<<<<<' -e '>>>>>>>' -e '^=======$' -- .github github` exits 1 and prints nothing
  - Verification: `$ grep -c 'name: "scope/' .github/labels.yml` prints `13` and `$ grep -c 'name: "autorelease: ' .github/labels.yml` prints `2`
  - Verification: `$ git grep -n -e 'name: "type/' -e 'name: "priority/' -e 'name: "status/' -e 'name: "release"' -e 'name: "needs-split"' -e 'name: "source/' -e 'name: "budget/' -- .github/labels.yml` exits 1 and prints nothing
  - Verification: `$ yq -r '.rulesets[0].rules[] | select(.type == "required_status_checks") | .parameters.required_status_checks[].context' github/repository.yaml` prints `CI gate` and then `PR title / Semantic PR title`
  - Verification: `$ ! grep -n 'release-caller' github/repository.yaml`

- [ ] 1.3 Take `.github/CODEOWNERS` from the render, because `copier update` writes no file whose template did not change and the template's `CODEOWNERS.jinja` is the same at v0.8.15 and at v0.11.0: run `$ copier copy --vcs-ref v0.11.0 --defaults --overwrite --data-file .copier-answers.yml https://github.com/dan-petty/github-workflows.git /tmp/render-492`, then `$ cp /tmp/render-492/.github/CODEOWNERS .github/CODEOWNERS` and `$ git add .github/CODEOWNERS`. The file gets the third line of the header, which names the answer `code_owner`, and keeps `* @dan-petty`.
  - Verification: `$ diff -u /tmp/render-492/.github/CODEOWNERS .github/CODEOWNERS` prints nothing
  - Verification: `$ grep -c '^# ' .github/CODEOWNERS` prints `3` and `$ tail -n 1 .github/CODEOWNERS` prints `* @dan-petty`

- [ ] 1.4 Prove that the three files equal the render of v0.11.0 with these answers. Run `$ copier copy --vcs-ref v0.11.0 --defaults --overwrite --data-file .copier-answers.yml https://github.com/dan-petty/github-workflows.git /tmp/render-492` again and compare each of the three files with it. A difference stops the work, and the agent comments it; the fix is a change of an answer, never an edit of a generated file.
  - Verification: `$ diff -u /tmp/render-492/.github/labels.yml .github/labels.yml && diff -u /tmp/render-492/github/repository.yaml github/repository.yaml && diff -u /tmp/render-492/.github/CODEOWNERS .github/CODEOWNERS` prints nothing
  - Verification: `$ diff <({ yq '.[].name | select(test("^scope/")) | sub("^scope/"; "")' .github/labels.yml; printf '%s\n' ci deps docs main spec; } | LC_ALL=C sort -u) <(yq '.jobs."pr-title".with.scopes | trim' .github/workflows/pr-title.yml | LC_ALL=C sort)` prints nothing, which is the first scenario of the requirement `infra declares the scopes of its own titles`

- [ ] 1.5 Commit the change with the subject `fix(ci): resolve the Copier conflicts of the template v0.11.0 update`, then run `$ copier update --defaults`, which refuses a dirty tree and therefore runs on the committed tree. It prints `Keeping template version 0.11.0` and writes no file, so the next copier update of infra has nothing to merge.
  - Verification: `$ copier update --defaults` prints `Keeping template version 0.11.0`
  - Verification: `$ git status --porcelain` prints nothing

## 2. Name the files that exist in README.md

Kind: documents. Reads: `README.md`, `.github/workflows/pr-title.yml`, `.github/workflows/release.yml`, `.github/workflows/ci.yml`. Changes: `README.md`.

- [ ] 2.1 In the paragraph of "Pin a release" that starts `Each pin has one owner.`, replace its five lines from `the callers ...` to `workflows alone.` with these four lines, word for word, so that the callers are the two files that the template renders:
  ```
  the callers `.github/workflows/pr-title.yml` and `.github/workflows/release.yml` of a repository,
  and the copier update of the template moves their pins. Renovate moves each other pin, such as the
  workflow callers in `ci.yml`. A release of infra holds no reusable workflow and no repository
  template, so Renovate leaves legacy callers of infra workflows alone.
  ```
  `templates/repository/.github/workflows/` of v0.11.0 holds `pr-title.yml.jinja` and `release.yml.jinja` and no labels workflow, and `git ls-files .github/workflows` of infra lists `ci.yml`, `pr-title.yml` and `release.yml`, so `.github/workflows/labels.yml` exists in neither. Keep the lines before and after the replaced ones, and each other sentence, as they are.
  - Verification: `$ ! git grep -n 'workflows/labels\.yml' -- README.md`
  - Verification: `$ git grep -c 'workflows/pr-title\.yml' -- README.md` prints `README.md:2` and `$ git grep -c 'workflows/release\.yml' -- README.md` prints `README.md:2`

- [ ] 2.2 In the section "Releases", replace `.github/workflows/release-caller.yml` with `.github/workflows/release.yml`, so that the sentence names the caller that the template renders and that holds the job `release`.
  - Verification: `$ ! git grep -n 'release-caller' -- README.md`

- [ ] 2.3 In the paragraph that starts `release-please reads the type of each commit`, replace `.github/workflows/pr-title-caller.yml` with `.github/workflows/pr-title.yml`, and replace the four lines from `gives must be in the input` to `the caller too.` with these five lines, word for word, because the answer `scopes` holds the scopes of the caller and of the `scope/*` labels, and the caller reads no file:
  ```
  gives must be in the input `scopes` of the caller, which holds the scopes of the Copier answer
  `scopes`, and `ci`, `deps`, `docs`, `main` and `spec` of every repository. The template writes the
  `scope/*` labels of `.github/labels.yml` from that answer too. The workflow reads no file, so change
  the scopes with `copier update --data scopes=<scopes>`, not in the caller and not in the labels file.
  The next version comes from the types:
  ```
  Keep the lines before and after the replaced ones, and each other sentence, as they are.
  - Verification: `$ ! git grep -n 'pr-title-caller' -- README.md`
  - Verification: `$ git grep -n 'which holds the scopes of the Copier answer' -- README.md` prints one line of that paragraph

## 3. Run the commands of the two jobs that the change touches

Kind: other. Reads: `README.md` ("Checks"), `.yamllint.yaml`, `.gitleaks.toml`. Changes: none.

- [ ] 3.1 Run the commands of the job `Workflows / Lint` on the tree of the change: `$ actionlint`, `$ git ls-files -z '*.sh' | xargs -0 -r shellcheck`, `$ zizmor --offline .github/` and `$ git ls-files -z '*.yaml' '*.yml' | xargs -0 -r yamllint --strict`. The change touches two callers and three YAML files, and the job runs each of these four commands; the validator of the Renovate config reads no file of the change. A failure stops the work, and the agent comments the output.
  - Verification: `$ git ls-files -z '*.yaml' '*.yml' | xargs -0 -r yamllint --strict` exits 0
  - Verification: `$ actionlint` exits 0
  - Verification: `$ zizmor --offline .github/` prints `No findings to report.`
  - Verification: `$ git ls-files -z '*.sh' | xargs -0 -r shellcheck` exits 0

- [ ] 3.2 Run the command of the job `Private-data guard` on the tree of the change: `$ scripts/private-data-scan.sh dir .`. It prints the warning that `PRIVATE_DOMAINS` is not set, because no file of the change holds a real domain, and it ends with `no leaks found`.
  - Verification: `$ scripts/private-data-scan.sh dir .` exits 0 and prints `no leaks found`

## Workflow follow-up

- Pending an agent: after the merge, run `gh pr list --repo dan-petty/infra --head renovate/https-github.com-dan-petty-github-workflows.git-0.x --state all --json number,state` and post one comment with the result: `[]`, or one pull request whose `state` is `CLOSED`, when Renovate closed the pull request of the template update, because `.copier-answers.yml` holds the newest release. When Renovate rebased that pull request instead, the command prints one pull request with `state` `OPEN` and `gh pr view <number> --repo dan-petty/infra --json mergeable --jq .mergeable` prints `MERGEABLE`.
- A follow-up issue of dan-petty/github-workflows adds `openspec/config.yaml` to `_skip_if_exists` of `copier.yml`: infra's file holds its own product line in the `context` block, and the render of v0.11.0 writes the placeholder `Product: <one line: what this repository makes, for whom, and its main constraints>.`, so the next change of the template to that file conflicts as #225 describes.
