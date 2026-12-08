# Tasks

## 1. Turn on GKE Dataplane V2 in the gcp-gke module

Kind: manifest. Reads: `tf/modules/gcp-gke/main.tf`, `tf/examples/gcp/gcp.tfvars.example`,
`tf/.trivyignore.yaml`. Changes: `tf/modules/gcp-gke/main.tf`.

- [x] 1.1 In `tf/modules/gcp-gke/main.tf`, in the `module "gke"` call, replace the closing `]` of the
  `master_authorized_networks` block (line 93) and the blank line and the `node_pools = [` line that
  follow it with the six lines below, and change no other line of the file.

  ```hcl
  ]

  # GKE Dataplane V2 always enforces the Kubernetes NetworkPolicy objects of the workloads (trivy
  # GCP-0056). It replaces the legacy Calico dataplane, so network_policy stays at its default false.
  datapath_provider = "ADVANCED_DATAPATH"

  node_pools = [
  ```

  - Verification: `$ grep -c 'datapath_provider *= *"ADVANCED_DATAPATH"' tf/modules/gcp-gke/main.tf`
    prints `1`.
- [x] 1.2 Prove that the finding of the example is gone.
  - Verification: `$ trivy config --format json --tf-vars tf/examples/gcp/gcp.tfvars.example tf/examples/gcp | jq '[.Results[]?.Misconfigurations[]? | select(.ID=="GCP-0056")] | length'`
    prints `0`, where the same command printed `1` before the edit.
- [x] 1.3 Prove that no ignore entry carries the finding.
  - Verification: `$ trivy config --ignorefile "$(mktemp)" --format json --tf-vars tf/examples/gcp/gcp.tfvars.example tf/examples/gcp | jq '[.Results[]?.Misconfigurations[]? | select(.ID=="GCP-0056")] | length'`
    prints `0`, and `$ grep -c GCP-0056 tf/.trivyignore.yaml` prints `0`.
- [x] 1.4 Run the format check and the linter of the OpenTofu job on the tree.
  - Verification: `$ tofu fmt -check -recursive tf/ && tflint --recursive --config "$PWD/.tflint.hcl"`
    exits 0 and prints no file name.
- [x] 1.5 Prove the module through its example, and run the trivy command of the OpenTofu job on it.
  - Verification: `$ tofu -chdir=tf/examples/gcp init -backend=false && tofu -chdir=tf/examples/gcp validate`
    exits 0, and `$ trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' --tf-vars tf/examples/gcp/gcp.tfvars.example tf/examples/gcp`
    exits 0.

## 2. Turn on the network policy agent of the VPC CNI in the aws-eks module

Kind: manifest. Reads: `tf/modules/aws-eks/main.tf`, `tf/examples/aws/aws.tfvars.example`. Changes:
`tf/modules/aws-eks/main.tf`.

- [x] 2.1 In `tf/modules/aws-eks/main.tf`, replace the three lines of the `vpc-cni` entry of `addons`
  with the five lines below, and change no other line of the file.

  ```hcl
  vpc-cni = {
    before_compute       = true
    configuration_values = jsonencode({ enableNetworkPolicy = "true" })
  }
  ```

  - Verification: `$ grep -cE 'enableNetworkPolicy"? *[=:] *"true"' tf/modules/aws-eks/main.tf`
    prints `1`.
- [x] 2.2 Run the format check and the linter of the OpenTofu job on the tree.
  - Verification: `$ tofu fmt -check -recursive tf/ && tflint --recursive --config "$PWD/.tflint.hcl"`
    exits 0 and prints no file name.
- [x] 2.3 Prove the module through its example, and run the trivy command of the OpenTofu job on it.
  - Verification: `$ tofu -chdir=tf/examples/aws init -backend=false && tofu -chdir=tf/examples/aws validate`
    exits 0 and the validate output ends with `Success! The configuration is valid.`, and
    `$ trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' --tf-vars tf/examples/aws/aws.tfvars.example tf/examples/aws`
    exits 0.

## 3. Say GKE Dataplane V2 and the replacement in the gcp-gke README

Kind: documents. Reads: `tf/modules/gcp-gke/README.md`, `tf/modules/gcp-gke/main.tf`. Changes:
`tf/modules/gcp-gke/README.md`.

- [x] 3.1 In `tf/modules/gcp-gke/README.md`, after the line `  nodes egress.` that ends the bullet
  "The nodes are private (trivy GCP-0059)", insert the four lines below with no blank line before
  them, so that the bullet is the last one of the section Behavior, and change no other line of the
  file.

  ```markdown
  - The cluster uses GKE Dataplane V2 (`datapath_provider = "ADVANCED_DATAPATH"`), which always enforces
    the Kubernetes NetworkPolicy objects of the workloads (trivy GCP-0056). `network_policy` stays at its
    default `false`: the upstream submodule `safer-cluster` sets the same pair, because Dataplane V2 and
    the Calico network policy add-on conflict.
  ```

  - Verification: `$ grep -c 'GKE Dataplane V2' tf/modules/gcp-gke/README.md` prints at least `1`.
- [x] 3.2 In `tf/modules/gcp-gke/README.md`, append the paragraph below at the end of the section
  Upgrade of an existing cluster, after the sentence that ends "replaces the root module under the
  same name.", and change no other line of that section.

  ```markdown
  GKE Dataplane V2 can only be set when GKE creates a cluster, and `datapath_provider` is `ForceNew` in
  the Google provider. The first release with this setting therefore replaces a cluster that an earlier
  release of the module made, and its node pool with it. The module default is `deletion_protection =
  true`, so `tofu apply` stops with "Cannot destroy cluster because deletion_protection is set to
  true" until the consumer sets `deletion_protection = false`; the apply then replaces the cluster,
  and the workloads come back from the manifests of the consumer.
  ```

  - Verification: `$ grep -c 'deletion_protection.*false' tf/modules/gcp-gke/README.md` prints at
    least `1`, and `$ grep -c 'GKE Dataplane V2' tf/modules/gcp-gke/README.md` prints at least `1`.

## 4. Say the network policy agent in the aws-eks README

Kind: documents. Reads: `tf/modules/aws-eks/README.md`, `tf/modules/aws-eks/main.tf`. Changes:
`tf/modules/aws-eks/README.md`.

- [x] 4.1 In `tf/modules/aws-eks/README.md`, insert the nine lines below as a new bullet of the
  section Behavior, after the bullet that starts "The cluster gets the EKS add-ons `vpc-cni`", and
  change no other line of that section.

  ```markdown
  - The `vpc-cni` add-on sets `configuration_values = jsonencode({ enableNetworkPolicy = "true" })`, so
    the network policy agent of the Amazon VPC CNI enforces the Kubernetes NetworkPolicy objects of the
    workloads with eBPF. The agent runs in its standard mode, so a new Pod allows its traffic until its
    policies are programmed: the module sets no `NETWORK_POLICY_ENFORCING_MODE`, and the strict mode
    stays a choice of the consumer. The add-on takes the newest version, which meets the minimum
    `v1.14.0-eksbuild.3` of the agent, and the agent needs Linux kernel 5.10 on each node, the kernel of
    the latest EKS optimized Amazon Linux and Bottlerocket AMIs. The agent uses the ports 8162 and 8163
    of each node for its metrics and its health probes. On a cluster of an earlier release, AWS updates
    the add-on in place (`aws eks update-addon`), and each `aws-node` Pod gets a second container.
  ```

  - Verification: `$ grep -c 'NetworkPolicy' tf/modules/aws-eks/README.md` prints at least `1`.

## 5. Write the facts of the GKE replacement in the pull request body

Kind: documents. Reads: `tf/modules/gcp-gke/README.md`, `github/repository.yaml`. Changes: the body of
the pull request, which the squash merge writes into the commit body.

- [x] 5.1 Add the paragraph below to the body of the pull request, after the line that starts
  `Change:`, and change nothing else of the body that the checks of the pull request read.

  ```markdown
  This release replaces the GKE cluster of an earlier release of the module `tf/modules/gcp-gke`: GKE
  cannot set Dataplane V2 on an existing cluster, and `datapath_provider` is `ForceNew` in the Google
  provider. The module default `deletion_protection = true` stops the apply with "Cannot destroy
  cluster because deletion_protection is set to true", so a consumer sets `deletion_protection =
  false` before `tofu apply` replaces the cluster.
  ```

  - Verification: an agent opens the pull request on GitHub and reads its body: the paragraph above is
    there once, and the section "Upgrade of an existing cluster" of `tf/modules/gcp-gke/README.md`
    holds the same two facts.

## 6. Run the checks of the OpenTofu job over the tree

Kind: other. Reads: `README.md` ("Checks"), `tf/`, `tf/examples/`. Changes: none.

- [x] 6.1 Run the format check and the linter of the OpenTofu job over the whole tree.
  - Verification: `$ tofu fmt -check -recursive tf/ && tflint --recursive --config "$PWD/.tflint.hcl"`
    exits 0 and prints no file name.
- [x] 6.2 Run the trivy command of the OpenTofu job on each example that this change touches.
  - Verification: `$ trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' --tf-vars tf/examples/gcp/gcp.tfvars.example tf/examples/gcp`
    exits 0, and `$ trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' --tf-vars tf/examples/aws/aws.tfvars.example tf/examples/aws`
    exits 0.
- [x] 6.3 Validate both examples with OpenTofu, as the OpenTofu job does.
  - Verification: `$ tofu -chdir=tf/examples/gcp init -backend=false && tofu -chdir=tf/examples/gcp validate`
    exits 0, and `$ tofu -chdir=tf/examples/aws init -backend=false && tofu -chdir=tf/examples/aws validate`
    exits 0.

## Workflow follow-up

- Pending an agent: after the merge, in a checkout of `origin/main`, run
  `grep -n 'datapath_provider *= *"ADVANCED_DATAPATH"' tf/modules/gcp-gke/main.tf`,
  `grep -nE 'enableNetworkPolicy"? *[=:] *"true"' tf/modules/aws-eks/main.tf`,
  `trivy config --format json --tf-vars tf/examples/gcp/gcp.tfvars.example tf/examples/gcp | jq '[.Results[]?.Misconfigurations[]? | select(.ID=="GCP-0056")] | length'`,
  `grep -c GCP-0056 tf/.trivyignore.yaml`,
  `tofu -chdir=tf/examples/gcp init -backend=false && tofu -chdir=tf/examples/gcp validate` and
  `tofu -chdir=tf/examples/aws init -backend=false && tofu -chdir=tf/examples/aws validate`, and post
  one comment that quotes the two lines with their numbers, the count that trivy prints, the count
  that the `grep -c GCP-0056` prints and the exit status of each command. The check passes when the
  first quoted line reads `datapath_provider = "ADVANCED_DATAPATH"`, the second reads
  `configuration_values = jsonencode({ enableNetworkPolicy = "true" })`, the trivy count is `0`, the
  `grep -c GCP-0056` count is `0`, and the two `tofu` command chains exit 0.
