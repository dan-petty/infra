# The root of the public repositories of dan-petty

This root holds the GitHub settings of the public repositories of the owner account, as ADR 0041 of
dan-petty/devops-cli says. Each entry of `repositories.yaml` calls the module
`tf/modules/github-repository` by a relative path, so the root and the module change in one pull
request. The file holds the entries of the eight public repositories that are not archived:
`dotfiles`, `devcontainer-features`, `dreamscaper`, `devtools`, `infra`, `github-workflows`,
`danielpetty.com` and `devops-cli`. Archived and private repositories stay out of the root.

## The file of the entries

`repositories.yaml` maps the name of a repository to the optional fields of the module (the README
of the module lists them). Each value is a map, and `{}` takes the defaults of the module.

```yaml
example-repository:
  description: An example repository.
  visibility: public
```

An entry also names `ruleset_id`, the ID of the live ruleset `main`. An entry with a `release` also
names `release_policy_id`, the ID of the live branch policy `main` of the environment `release`.
An entry with `github_pages: true` names `github_pages_policy_id`, the ID of the live branch policy
`main` of the environment `github-pages`. None of them is a setting of the module: the root removes
all three before the call, and the import blocks read them.

The output `repositories` has a precondition: when an entry holds a key that the module does not
name, the plan fails and the message names the key. The conversion of an entry to the type of the
module drops an unknown key without an error, so the precondition reads the raw value of the file.
The list `allowed_keys` in `main.tf` holds the fields of the module. Add a field to it when the
module gets one.

## The import blocks

`main.tf` holds `import` blocks with `for_each` over the entries, so the first apply of an entry
changes no setting on GitHub. Each entry imports its repository, its vulnerability alerts setting
and its workflow permissions with the ID `<repository>`. An entry with a `ruleset_id` also imports
its ruleset `main` with the ID `<repository>:<ruleset_id>`. An entry with a `release` also imports
its environment (`<repository>:release`), its branch policy
(`<repository>:release:<release_policy_id>`) and its variable
(`<repository>:release:RELEASE_APP_CLIENT_ID`). An entry with `pages` imports its Pages site
(`<repository>`), an entry with `github_pages: true` imports its environment
(`<repository>:github-pages`) and branch policy (`<repository>:github-pages:<github_pages_policy_id>`),
and an entry with `collaborators` imports its collaborator set (`<repository>`). The plan of an import prints `N to
import, 0 to add, 0 to change, 0 to destroy`. An import block for a resource that the state holds
does nothing, so the blocks stay in the code, and a plan after a loss of the state imports again.

Add an entry for a live repository in this order:

1. Read the live values with `devops gh api repos/<owner>/<repository>`, and the ID of the ruleset
   with `devops gh api repos/<owner>/<repository>/rulesets`. For a repository with an environment
   `release`, read the ID of its branch policy with
   `devops gh api repos/<owner>/<repository>/environments/release/deployment-branch-policies`.
2. Write only the values that differ from the defaults of the module, the `ruleset_id` and, for a
   release, the `release_policy_id`.
3. Run `devops tf plan tf/github/dan-petty`. A line that says `to change`, `to add` or `to destroy`
   means that a value of the entry differs from the live value. Fix the entry, not GitHub.

The provider models no `code_quality` rule and no `code_coverage` rule. An update of the ruleset
`main` drops each such rule that the live ruleset holds
(integrations/terraform-provider-github#3664). So `devops tf converge` first moves these rules to a
second ruleset `quality`, as "Converge" says. The module does not manage `quality`, and the root
imports no ID of it.

The plan fails on the output `imports` when an entry holds a `release` and no `release_policy_id`,
or holds `github_pages: true` and no `github_pages_policy_id`.

## The first plan

The entries hold the live values of 2026-12-03. The first plan, with an empty state and the empty
rule kept, printed:

```text
Plan: 44 to import, 0 to add, 1 to change, 0 to destroy.
```

That is 32 imports for the repository, its vulnerability alerts setting, its workflow permissions
and its ruleset `main` of each of the eight entries, and 12 imports of the environment `release`,
its branch policy and its variable of `devtools`, `infra`, `github-workflows` and `devops-cli`.

The one change was the ruleset `main` of `danielpetty.com`. The live ruleset held a rule of required
status checks with no check. The provider needs at least one check, so the module cannot write that
rule, and the plan removed it (dan-petty/infra#382). The first apply of `devops tf converge` on
2026-12-03 imported 44 resources, changed 0 and left no drift. The empty rule is deleted, so a plan
of the state now shows no change. The plan reads the vulnerability alerts setting of a repository
only with a token of the owner. The entry `github-workflows` holds `vulnerability_alerts: false`, as
the live setting.

The module does not write the ruleset field `require_extra_approval_for_unattributed_changes`. The
live value differs by repository: true for `devtools`, `infra`, `github-workflows` and
`devcontainer-features`, and false for `dreamscaper`, `danielpetty.com` and `devops-cli`. The root
cannot manage this field, and `devops tf drift` does not report it.

## Converge

`devops tf converge tf/github/dan-petty` does the whole sequence in one command (ADR 0046 of
dan-petty/devops-cli). An agent runs it, after the owner merges the pull request that changes the
root: the merge is the approval. The steps, in order:

1. Check the checkout. It is a clone of this repository on `main`, at `origin/main`, with a clean
   tree. An ignored file other than `.terraform` makes the tree not clean, because OpenTofu reads
   `terraform.tfvars`.
2. Move the rules `code_quality` and `code_coverage` out of the live ruleset `main` of each
   repository to a ruleset `quality`. The ruleset `quality` has the same branch condition,
   enforcement `active` and no bypass actor, and it exists before `main` loses a rule. The old
   `main` is saved first, outside the checkout. A repository without these rules is skipped.
3. Run `tofu init`, and `tofu plan` with a saved plan file.
4. Check the counts of the plan. The command stops before the apply when the plan destroys or
   replaces a resource, or creates or updates a resource of a type other than `github_repository`,
   `github_repository_ruleset` and `github_repository_vulnerability_alerts`. An import is no
   change, so it passes.
5. Apply that saved plan.
6. Check the drift. The command fails when drift remains.

Each step is safe to run twice, so a run that stopped can start again once (1 retry, then stop). A stop in
steps 3 and 4 leaves the move of step 2 done, and each rule stays in force. Run it from the root of
the clone, with the variables of "Plan and apply" set:

```sh
git switch main && git pull --ff-only
devops tf converge tf/github/dan-petty --dry-run   # prints the requests, makes none
devops tf converge tf/github/dan-petty
```

The command accepts this root only. A change that adds an entry runs through the same command after
the merge. The agent writes the result of `--dry-run` in the issue before the run. After the run, a
second agent runs `devops tf drift tf/github/dan-petty` and checks that it exits 0. It posts one
comment that compares the result with the acceptance criteria. When a step or that review fails, the
agent stops and comments the evidence. A change that the command refuses stays unapplied: the agent
does not run `devops tf apply`. The first run of 2026-12-03 imported 44 resources, changed 0 and found no drift.

## The state

The backend is `kubernetes`, with the namespace `tofu-state` and the suffix `github-dan-petty`.
The state is in the cluster, so only a caller that holds a kubeconfig of the cluster can plan or
converge this root. CI runs `tofu init -backend=false`, so a check needs neither the cluster nor a
token.

No workflow plans or applies this root. The repository is public, so a fork pull request can start
a workflow, and a workflow that held a cluster credential or a settings token would be a risk. The
repository registers no runner scale set for that reason (the rule "Self-Hosted Actions Runners" of
dan-petty/homelab). An agent runs `devops tf converge` from a machine that reaches the
cluster.

## Plan and apply

The commands below are `devops tf` commands, which run `tofu` with no other logic. Run them from the
root of a clone of this repository. Set the variables once:

```sh
export KUBE_CONFIG_PATH="$HOME/.kube/config"   # the kubeconfig that reaches the cluster
export KUBE_CTX="<the context of the cluster>"
export GITHUB_TOKEN="<a token with admin rights on each repository of the file>"
devops tf init tf/github/dan-petty
```

To review a change, an agent checks out its branch and runs the plan. A second agent compares the
plan with the entry change in one comment. The owner merges the pull request when the plan shows
what the change needs:

```sh
devops tf plan tf/github/dan-petty
```

Do not apply from a branch, and do not run `devops tf apply` on this root. The apply stays inside
`devops tf converge`, which the merge approves (see "Converge"). It runs from `main` at
`origin/main`, and `devops tf apply` and `devops tf destroy` still refuse an agent. To check the
drift alone, run `devops tf drift tf/github/dan-petty`. The command exits 0 when no drift remains.

A pull request that changes `repositories.yaml` gets no plan comment, because no workflow runs the
plan.

The version of OpenTofu is in two places: `required_version` in `versions.tf`, and the devtools
image of CI. Change both places in one pull request. The preset `renovate/base.json` stops Renovate
from updating `required_version`, because Renovate reads the versions of Terraform, not of OpenTofu.
The lower bound of each file in `tf/modules` and `tf/examples` stays at or below this pin.

The module creates no secret and no webhook, and `tests/test-tf-github-resources.sh` fails CI when
a resource of a secret or a webhook appears under `tf/`. An agent sets the secret `RELEASE_APP_PRIVATE_KEY` of the environment `release`
with `devops repos onboard dan-petty/<repository> --plan`, then `--confirm`. Row 6 seals the stored
key by reference and prints 0 characters of it. A second agent runs the plan again with `--only 6`
and posts one comment when row 6 reads present. A new key of the GitHub App needs the login of a
person at GitHub. So a person makes it and stores it with `devops config set`. Then the agent adds
`--rotate-release-key` to seal it, and the person revokes the old key after one read with the new
key succeeds. A key that someone printed, pasted or committed stays with a person, because an agent
would see the value.

## Checks

`tests/test-tf-github-root.sh` runs `tofu test` in this folder with a mock provider. It plans the
file of the entries, a file with known keys and a file with an unknown key, and it reads the IDs of
the import blocks, with and without a `release`. Each run sets `import_existing` to false, because
OpenTofu 1.13.11 crashes on an import block under a mock provider. So the import blocks get no
offline run: `tofu validate` reads them, and the plan of a run against GitHub proves them. The
job `tofu` of `ci.yml` runs `tofu fmt`, tflint, `trivy config` and `tofu validate` on this folder
(README.md, "Checks").
