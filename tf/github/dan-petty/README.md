# The root of the public repositories of dan-petty

This root holds the GitHub settings of the public repositories of the owner account, as ADR 0041 of
dan-petty/devops-cli says. Each entry of `repositories.yaml` calls the module
`tf/modules/github-repository` by a relative path, so the root and the module change in one pull
request. The file holds no entry yet.

## The file of the entries

`repositories.yaml` maps the name of a repository to the optional fields of the module (the README
of the module lists them). Each value is a map, and `{}` takes the defaults of the module.

```yaml
example-repository:
  description: An example repository.
  visibility: public
```

The output `repositories` has a precondition: when an entry holds a key that the module does not
name, the plan fails and the message names the key. The conversion of an entry to the type of the
module drops an unknown key without an error, so the precondition reads the raw value of the file.
The list `allowed_keys` in `main.tf` holds the fields of the module. Add a field to it when the
module gets one.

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
empty file, a file with known keys and a file with an unknown key. The job `tofu` of `ci.yml` runs
`tofu fmt`, tflint, `trivy config` and `tofu validate` on this folder (README.md, "Checks").
