# Design

## Decisions
- **The pin names the release `v0.4.1`.** The issue names it, and the job `k8s-validate` pins the same commit. The newer release `v0.5.0` changes no file of the lint. Renovate moves both pins.
- **The job `workflows` has no condition, and `allowed-skips` does not name it.** The check then has the name `Workflows / Lint` on each run, as the README of the library says. A skip of the lint fails `CI gate`.
- **The job `workflows` grants `contents: read`.** `ci.yml` has `permissions: {}`, and a called workflow cannot raise the permissions of its caller. `actionlint` does not report a missing grant.
- **The job `k8s` leaves with no other job in its place.** `gate` needs `changes` and `k8s-validate`, the two jobs that `k8s` reported.
- **`zizmor` stays in `pyproject.toml` and `uv.lock`.** No commit hook and no script of `tests/` runs it. A local run needs it (README.md, "Checks"). The check `zizmor` of `devops ci` takes it from `.venv` (`src/devops_cli/roadmap/runner_tools.py` of devops-cli), and a scenario of the change `238-delete-the-orphan-bootstrap-script-and` runs that check.
- **`actionlint` and `shellcheck` stay in `mise.toml`, and `.github/actionlint.yaml` stays.** A local run uses them. `lint.yml` ignores the label `ubuntu-26.04` itself, but a local `actionlint` reads the label from the file.

## Rejected alternatives
- **Call `lint.yml` only when a path filter matches.** GitHub names the check of a skipped call `Workflows`, so the check has two names. A filter can also miss a file of `.github/` that zizmor reads.
- **Delete `zizmor` from `pyproject.toml` and run it from a clone of the library.** The check `zizmor` of `devops ci` then finds no program in the checkout.
- **Move the `zizmor` pin to `mise.toml`.** It keeps a second pin, and `devops ci` still takes the program from `.venv`.
- **Keep the local jobs next to the call.** They run the same three linters a second time.
- **A test that reads `ci.yml`.** It asserts the content of a workflow (owner decision). `actionlint` and a live run prove the call.
