# Proposal: add the root tf/github/dan-petty

## Why
ADR 0041 of dan-petty/devops-cli puts the OpenTofu root of the public repositories of the owner account in this repository (#241). The module `github-repository` exists (#240). No root calls it.

ADR 0041 section 5 plans a CI apply on a runner scale set of this repository in the cluster. The owner decided on 2026-12-02 not to register a scale set to a public repository (the rule "Self-Hosted Actions Runners" of dan-petty/homelab). A fork pull request of a public repository can start a workflow, so a cluster credential or a settings token must not sit in one. The owner runs the plan and the apply by hand, with `devops tf`.

## What Changes
- `tf/github/dan-petty`: OpenTofu 1.13.11 and `integrations/github` 6.13.0 at exact versions, the lock file, the `kubernetes` backend (namespace `tofu-state`, suffix `github-dan-petty`; the kubeconfig of the owner reaches the cluster), the call of the module by the relative path `../../modules/github-repository`, and `repositories.yaml` with no entry. The output `repositories` has a precondition that fails the plan on a key that the schema does not name. The offline test is `tests/repositories.tftest.hcl`.
- `.github/workflows/ci.yml`: the job `tofu` adds the root to its `examples`, and the job `repository-checks` runs `tests/test-tf-github-root.sh` and `tests/test-tf-github-resources.sh`. The second script is the guard against a direct `github_*` secret or webhook resource under `tf/`.
- `.github/renovate.json` stops Renovate from changing the exact `required_version` of the root to a version of Terraform.
- The README of the root names the commands of the owner (`devops tf init`, `plan`, `apply` and `drift`), and the rows of `README.md`, `tf/modules/README.md` and `tf/modules/github-repository/README.md`.

## Capabilities
### New Capabilities
- `tf-github-root`: the root of the public repositories of the owner account, which CI checks without a cluster and the owner plans and applies by hand.

## Impact
- No workflow, no GitHub App, no environment, no runner label and no tfcmt belong to this change. The runner item dan-petty/homelab#642 closes as not planned, and dan-petty/devtools#199 (tfcmt) has no user here.
- ADR 0041 section 5 (CI applies after the approval) and its rejected option "An apply by the owner from a terminal" no longer hold for the public root. A comment on dan-petty/devops-cli#7497 records the decision.
- The private root of dan-petty/homelab belongs to dan-petty/homelab#643.
- dan-petty/infra#242 and #243 add the entries of `repositories.yaml`.
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-02 with OpenTofu 1.13.11, the version of the devtools image that `ci.yml` uses. `tofu init -backend=false -lockfile=readonly` reads the lock file with no change, and `tofu test` passes three runs offline. The conversion of an entry to the object type of the module drops an unknown key, so the plan alone does not stop on it, and an `output` with a `precondition` over the raw value of `yamldecode` does. A failed precondition sets the output to null, so the test reads the key from a second output `unknown_keys`. The input `examples` of `opentofu.yml` at v0.8.1 takes one pattern on each line, so the root joins the scan of `trivy config` and `tofu validate`. `devops tf init`, `plan`, `apply` and `drift` exist and take a directory. The plan and the apply against the real state were not run: they need the kubeconfig and the token of the owner.

## Existing Tool Considered
OpenTofu with the provider `integrations/github` 6.13.0 (MIT), run by `devops tf`, which wraps `tofu`. The change adds no workflow, no command and no tool. The unknown-key precondition is the hand-written part that the alternatives check lists as missing. The change deletes no code.
