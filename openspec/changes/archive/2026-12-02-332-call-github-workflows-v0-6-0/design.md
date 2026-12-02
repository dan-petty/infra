# Design

## Decisions

- **One call of `k8s-validate.yml` runs `Validate` and `Repository checks` for the k8s filter.** The call gives `kustomize-roots`, `helm-charts`, `promtool-rules` and `check-targets`, so the old jobs `K8s run` and `K8s templates` become one call with two jobs.
- **A second call of `k8s-validate.yml` without a filter runs the private-data rules test and the Renovate preset test.** Both scripts need only `gitleaks` or `jq` of the image and run in seconds. The old private-data job ran its rules test on each event.
- **`CI gate` is one shell step.** `toJSON(needs)` goes into `env`, and `jq` reads the `result` of each job. The `jq` of the runner image is the same one that `changes.yml` uses.
- **The Renovate preset test keeps its `jq` cases and loses the Renovate run.** The Renovate release came from `npx`, a package install.
- **The line-length comment of yamllint stays only on the pins that are longer than 120 characters.**

## Rejected alternatives

- **Keep the Renovate extract and lookup with a library job.** No workflow of v0.6.0 runs Renovate on a fixture. The plan of the owner deletes these parts.
- **Keep the strict validator of the presets.** It needs `npx`, and `lint.yml` has no input for the files `renovate/base.json` and `renovate/k8s.json`. The action has the input `config_file_path`, so a new input of `lint.yml` can restore the check.
- **Keep `pyproject.toml` and `uv.lock` for the local pre-commit.** The devtools image holds `pre-commit`, so the files only pinned tools.
