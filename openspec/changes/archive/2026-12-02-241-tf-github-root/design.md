# Design

## Decisions

- **Keep the root in `tf/github/dan-petty`.**: ADR 0041 names the folder, and the layout table of `README.md` gets the row `tf/github/` for the roots of the owner account.
- **Call the module by the relative path `../../modules/github-repository`.**: The root and the module ship in one commit, and the tag pin of `README.md` ("Pin a release") binds a consumer in another repository.
- **Read the raw value of the file in the precondition.**: The conversion of an entry to the type of the module drops an unknown key before a validation can see it, and a `check` block only warns.
- **Put the precondition on `repositories` and the keys on `unknown_keys`.**: A failed precondition makes its own output null, so a test cannot read the key from it.
- **List the allowed keys in `main.tf`.**: The module has no output of its schema. A new field of the module that the list lacks fails the plan with a message that lists the allowed keys, so the failure is safe.
- **Let the owner plan and apply by hand with `devops tf`.**: The repository is public, so a fork pull request can start a workflow, and the owner chose not to register a runner scale set to it. `devops tf init`, `plan`, `apply` and `drift` wrap `tofu`, so the change writes no command. The backend sets no `in_cluster_config`, so the kubeconfig of the owner (`KUBE_CONFIG_PATH`, `KUBE_CTX`) reaches the state.
- **Add the root to `examples` of the job `tofu` and the two scripts to `repository-checks`.**: `opentofu.yml` scans and validates only the folders of `examples`, and `tofu test` and the guard need the scripts that the module test already uses.
- **Turn off the Renovate update of `required_version` for the root.**: The `terraform` manager reads the versions of Terraform for this field, and the root needs the OpenTofu version of the devtools image.

## Rejected alternatives

- **A `check` block for the unknown key.**: A failed check reports a warning and the plan goes on.
- **A typed `map(object({...}))` alone.**: The conversion drops the unknown key, so the plan goes on.
- **A CI script that parses `repositories.yaml`.**: The script runs outside the plan, and the plan must stop.
- **A workflow with a runner scale set of this repository (ADR 0041 section 5).**: The owner decided on 2026-12-02 not to register a scale set to a public repository.
- **GitHub-hosted runners with a cluster credential or a settings token.**: A fork pull request of a public repository can start the workflow.
