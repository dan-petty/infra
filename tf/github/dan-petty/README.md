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
Neither one is a setting of the module: the root removes both before the call, and the import
blocks read them.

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
(`<repository>:release:RELEASE_APP_CLIENT_ID`). The plan of an import prints `N to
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
(integrations/terraform-provider-github#3664). So before the first apply that changes `main`, the
owner moves these rules to a second ruleset `quality` in GitHub. The module does not manage
`quality`, and the root imports no ID of it.

The plan fails on the output `imports` when an entry holds a `release` and no `release_policy_id`.

## The first plan of the owner

The entries hold the live values of 2026-12-03. The first plan, with an empty state and the empty
rule kept, prints:

```text
Plan: 44 to import, 0 to add, 1 to change, 0 to destroy.
```

That is 32 imports for the repository, its vulnerability alerts setting, its workflow permissions
and its ruleset `main` of each of the eight entries, and 12 imports of the environment `release`,
its branch policy and its variable of `devtools`, `infra`, `github-workflows` and `devops-cli`. If
the owner already applied the entry `dotfiles` (#242), the plan prints `40 to import`.

The one change is the ruleset `main` of `danielpetty.com`. The live ruleset holds a rule of required
status checks with no check. The provider needs at least one check, so the module cannot write that
rule, and the plan removes it (dan-petty/infra#382). Before the first apply, the owner chooses one
way: delete the empty rule in GitHub (the plan then shows 0 to change), accept its removal in the
first apply (1 to change), or wait for a fix of the provider (1 to change until the fix). The plan
reads the vulnerability alerts setting of a repository only with a token of the owner. The entry
`github-workflows` holds `vulnerability_alerts: false`, as the live setting.

The module does not write the ruleset field `require_extra_approval_for_unattributed_changes`. The
live value differs by repository: true for `devtools`, `infra`, `github-workflows` and
`devcontainer-features`, and false for `dreamscaper`, `danielpetty.com` and `devops-cli`. The root
cannot manage this field, and `devops tf drift` does not report it.

## Steps of the owner

Only a person runs these steps. Run each command from the root of a clone of this repository, with
the variables of "Plan and apply by the owner" set.

1. Move the rules `code_quality` and `code_coverage` out of the live ruleset `main` of each
   repository, in this order: `devops-cli` (it holds both rules), `devcontainer-features`,
   `dreamscaper`, `devtools`, `infra`, `github-workflows`, and `dotfiles` if #242 did not move its
   rule. The provider has no block for either rule
   (integrations/terraform-provider-github#3664), so an update of `main` would drop them. Open
   `https://github.com/dan-petty/<repository>/settings/rules`, create a ruleset `quality` for the
   default branch with the same rules, enforcement `active` and no bypass actor, then remove the two
   rules from `main`. The entry `danielpetty.com` has neither rule. The module does not manage
   `quality`.
2. Decide dan-petty/infra#382 (the empty rule of `danielpetty.com`). The choice sets the counts of
   step 3:
   - Delete the empty rule in GitHub: expect `0 to change`.
   - Keep the rule and accept its removal in the first apply: expect `1 to change`.
   - Wait for a fix of the provider: the plan keeps `1 to change` until the fix, so do not apply
     before it.
3. Plan, and check the counts:

   ```sh
   plan_file="$(mktemp -t github-dan-petty.XXXXXX)"
   devops tf plan tf/github/dan-petty --out "$plan_file"
   ```

   Expect `44 to import, 0 to add, N to change, 0 to destroy`, where N is the count of step 2
   (`40 to import` after #242). Stop and fix the entry when the plan shows another `to change`,
   `to add` or `to destroy` count.
4. Apply the saved plan, and delete it:

   ```sh
   devops tf apply tf/github/dan-petty --plan-file "$plan_file"
   rm -f "$plan_file"
   ```

5. Check the drift. The command exits 0 when no drift remains:

   ```sh
   devops tf drift tf/github/dan-petty
   ```

## The state

The backend is `kubernetes`, with the namespace `tofu-state` and the suffix `github-dan-petty`.
The state is in the cluster, so only a person who holds a kubeconfig of the cluster can plan or
apply this root. CI runs `tofu init -backend=false`, so a check needs neither the cluster nor a
token.

No workflow plans or applies this root. The repository is public, so a fork pull request can start
a workflow, and a workflow that held a cluster credential or a settings token would be a risk. The
repository registers no runner scale set for that reason (the rule "Self-Hosted Actions Runners" of
dan-petty/homelab). The owner runs the plan and the apply from a machine that reaches the cluster.

## Plan and apply by the owner

Only a person applies (AGENTS.md). The commands below are `devops tf` commands, which run `tofu`
with no other logic. Run them from the root of a clone of this repository. Set the variables once:

```sh
export KUBE_CONFIG_PATH="$HOME/.kube/config"   # the kubeconfig that reaches the cluster
export KUBE_CTX="<the context of the cluster>"
export GITHUB_TOKEN="<a token of the owner with admin rights on each repository of the file>"
devops tf init tf/github/dan-petty
```

To review a change, check out its branch and run the plan. Read it, and merge the pull request when
it shows what you want:

```sh
devops tf plan tf/github/dan-petty
```

To apply, check out `main` after the merge, save the plan, read it, and apply that saved plan:

```sh
plan_file="$(mktemp -t github-dan-petty.XXXXXX)"
devops tf plan tf/github/dan-petty --out "$plan_file"
devops tf apply tf/github/dan-petty --plan-file "$plan_file"
rm -f "$plan_file"
devops tf drift tf/github/dan-petty   # exits 0 when no drift remains
```

A pull request that changes `repositories.yaml` gets no plan comment, because no workflow runs the
plan.

The version of OpenTofu is in two places: `required_version` in `versions.tf`, and the devtools
image of CI. Change both places in one pull request. The preset `renovate/base.json` stops Renovate
from updating `required_version`, because Renovate reads the versions of Terraform, not of OpenTofu.
The lower bound of each file in `tf/modules` and `tf/examples` stays at or below this pin.

The module creates no secret and no webhook, and `tests/test-tf-github-resources.sh` fails CI when
a resource of a secret or a webhook appears under `tf/`. A person or a command sets a secret.

## Checks

`tests/test-tf-github-root.sh` runs `tofu test` in this folder with a mock provider. It plans the
file of the entries, a file with known keys and a file with an unknown key, and it reads the IDs of
the import blocks, with and without a `release`. Each run sets `import_existing` to false, because
OpenTofu 1.13.11 crashes on an import block under a mock provider. So the import blocks get no
offline run: `tofu validate` reads them, and the plan of the owner proves them against GitHub. The
job `tofu` of `ci.yml` runs `tofu fmt`, tflint, `trivy config` and `tofu validate` on this folder
(README.md, "Checks").
