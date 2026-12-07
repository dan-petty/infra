# Proposal

## Why

The modules `tf/modules/gcp-gke` and `tf/modules/aws-eks` make clusters that enforce no Kubernetes
`NetworkPolicy`: a consumer can apply a `NetworkPolicy` object, but no component reads it, so each Pod
can connect to each Pod (#459). On GKE the gap is trivy finding GCP-0056 (MEDIUM), which the OpenTofu
job hides because it fails only on HIGH and CRITICAL (`README.md`, "Checks"); on EKS no trivy rule
names it, and the network policy feature of the Amazon VPC CNI stays off until the add-on gets
`{"enableNetworkPolicy": "true"}`. #182 holds the same gap for `tf/modules/azure-aks` only.

## What Changes

- `tf/modules/gcp-gke/main.tf`: the `module "gke"` call sets
  `datapath_provider = "ADVANCED_DATAPATH"`, so the cluster runs GKE Dataplane V2, which always
  enforces `NetworkPolicy`. `network_policy` stays at the submodule default `false`, the value that
  the upstream `safer-cluster` sets next to Dataplane V2. One comment names trivy GCP-0056, as the
  neighbouring comments name GCP-0059, GCP-0061 and GCP-0057.
- `tf/modules/aws-eks/main.tf`: the `vpc-cni` add-on gets
  `configuration_values = jsonencode({ enableNetworkPolicy = "true" })`, so the network policy agent
  of the Amazon VPC CNI enforces `NetworkPolicy` with eBPF. The add-on keeps `before_compute = true`
  and the newest version (`most_recent` defaults to `true`). The module sets no
  `NETWORK_POLICY_ENFORCING_MODE`, so the agent keeps its standard mode.
- `tf/modules/gcp-gke/README.md`: the section Behavior says that the cluster uses GKE Dataplane V2
  and enforces `NetworkPolicy`. The section Upgrade of an existing cluster says that
  `datapath_provider` is `ForceNew`, so the first release with the setting replaces a cluster that an
  earlier release made, and that the module default `deletion_protection = true` stops the apply with
  "Cannot destroy cluster because deletion_protection is set to true" until a consumer sets it to
  `false`.
- `tf/modules/aws-eks/README.md`: the section Behavior says that the `vpc-cni` add-on enforces
  `NetworkPolicy` in the standard mode, with the minimum version and kernel of the agent, its two
  ports on each node, and the in-place update of an existing cluster.
- The body of the pull request repeats the two facts about the GKE replacement, because the squash
  merge writes the pull request body into the commit body (`github/repository.yaml`).
- No input, variable, example, `tf/.trivyignore.yaml` entry or CI job changes: the two settings are
  fixed in the modules, so no consumer that leaves an input at its default keeps the gap.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `gcp-gke`: two added requirements, that the cluster enforces the Kubernetes NetworkPolicy and that
  the GCP-0056 fix needs no ignore entry.
- `terraform-aws-eks`: an added requirement, that the `vpc-cni` add-on enforces the Kubernetes
  NetworkPolicy.

## Impact

- Code: `tf/modules/gcp-gke/main.tf`, `tf/modules/aws-eks/main.tf`
- Documents: `tf/modules/gcp-gke/README.md`, `tf/modules/aws-eks/README.md`
- Consumers: GKE cannot set the dataplane of an existing cluster and the provider field is `ForceNew`,
  so the first release with this change replaces the GKE cluster of each consumer that applies it,
  and its workloads return only from the manifests of the consumer. The EKS cluster of each consumer
  gets the agent through an in-place add-on update, and each `aws-node` Pod gets a second container.
  Each consumer reads `tofu plan` before `tofu apply`, as the module README says.
- The change deletes no code and no test.

## Feasibility

Confirmed on 2026-12-07 against the real tree, the pinned upstream modules and the checks of the
OpenTofu job.

- **The finding and the fix.** With trivy 0.77.0,
  `trivy config --format json --tf-vars tf/examples/gcp/gcp.tfvars.example tf/examples/gcp | jq '[.Results[]?.Misconfigurations[]? | select(.ID=="GCP-0056")] | length'`
  prints `1`, for
  `terraform-google-modules/kubernetes-engine/google/modules/private-cluster/modules/private-cluster/cluster.tf:47`
  with the message "Cluster does not have a network policy enabled.". In a scratch copy of `tf/`
  with the `datapath_provider` line added to the `module "gke"` call, the same command prints `0`,
  and it prints `0` with `--ignorefile "$(mktemp)"` too, so no ignore entry is needed.
- **What clears the rule.** The checks bundle of trivy 0.77.0 holds
  `policies/cloud/policies/google/gke/enable_network_policy.rego`, whose `deny` skips a cluster that
  is Autopilot, that has `networkpolicy.enabled` true, or that has
  `dataplane_v2_enabled(cluster) if cluster.datapathprovider.value == "ADVANCED_DATAPATH"`. The rule
  therefore clears the finding for Dataplane V2 and for the Calico add-on alike; the choice between
  the two rests on the Google documentation and on the upstream module, not on the rule.
- **The submodule takes the input.** `tofu -chdir=tf/examples/gcp init -backend=false` fetched
  `terraform-google-modules/kubernetes-engine/google` 47.1.0 into
  `tf/examples/gcp/.terraform/modules/gcp_gke.gke`: `modules/private-cluster/variables.tf:117-121`
  declares `variable "datapath_provider"` with the default `"DATAPATH_PROVIDER_UNSPECIFIED"` and the
  description that `ADVANCED_DATAPATH` enables the Dataplane-V2 feature,
  `modules/private-cluster/cluster.tf:414` passes it to `google_container_cluster`, and
  `modules/private-cluster/variables.tf:783-787` keeps `network_policy` at `false`.
  `modules/safer-cluster/main.tf` of the same package sets
  `network_policy = var.datapath_provider == "ADVANCED_DATAPATH" ? false : true`.
- **The replacement.** `resource_container_cluster.go` of hashicorp/terraform-provider-google
  v8.12.0, the version that `tf/examples/gcp/versions.tf` pins, declares the field
  `datapath_provider` with `ForceNew: true` (line 2489) and the destroy guard with the message
  "Cannot destroy cluster because deletion_protection is set to true. Set it to false to proceed
  with cluster deletion." (line 5395).
- **OpenTofu 1.13.11 on the GCP example.** In the scratch copy with the line added,
  `tofu -chdir=tf/examples/gcp init -backend=false` and `tofu -chdir=tf/examples/gcp validate` exit
  0, and validate prints "Success! The configuration is valid, but there were some validation
  warnings": the warning is the deprecation of `numeric_id` in
  `terraform-google-modules/network/google`, and the scan and the validate step pass with it.
- **The EKS module takes the value.** `tofu -chdir=tf/examples/aws init -backend=false` fetched
  `terraform-google-modules/eks/aws` 21.30.2 into `tf/examples/aws/.terraform/modules/aws_eks.eks`:
  `variables.tf:689-716` types `addons` as a map of objects with
  `configuration_values = optional(string)` and `most_recent = optional(bool, true)`,
  `main.tf:882-892` passes `configuration_values = each.value.configuration_values` to
  `aws_eks_addon.before_compute`, the resource of the add-ons that have `before_compute = true`, and
  `variables.tf:706` defaults `resolve_conflicts_on_update` to `OVERWRITE`, so AWS updates the add-on
  of an existing cluster in place.
- **OpenTofu 1.13.11 on the AWS example.** In the scratch copy with the `configuration_values` line
  added, `tofu -chdir=tf/examples/aws init -backend=false` and `validate` exit 0, and validate prints
  "Success! The configuration is valid.". `tofu fmt -check -recursive tf/modules/gcp-gke
  tf/modules/aws-eks tf/examples/gcp tf/examples/aws` exits 0 and prints no file name, and
  `tflint --recursive --config .tflint.hcl` prints nothing.
- **The commands of the OpenTofu job.** With trivy 0.77.0 in the scratch copy,
  `trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs
  '**/.terraform' --tf-vars tf/examples/gcp/gcp.tfvars.example tf/examples/gcp` and the same command
  for `tf/examples/aws/aws.tfvars.example tf/examples/aws` exit 0. A scan of the whole `tf/` tree
  with no variable values reports GCP-0061, GIT-0001 and GIT-0003 before and after the change; the
  job scans each example folder and `tf/github/dan-petty`, as `README.md`, "Checks", says.
- **Trivy cannot prove the EKS part.** The checks bundle of 0.77.0 holds exactly four AWS EKS
  policies: `no_public_cluster_access`, `no_public_cluster_access_to_cidr`, `encrypt_secrets` and
  `enable_control_plane_logging`. No rule reads the network policy feature of the CNI, so
  `tofu validate` of `tf/examples/aws` is the proof of the EKS part and the AWS documentation is the
  proof of the feature.
- **The Amazon documentation** of the VPC CNI network policy
  (`https://docs.aws.amazon.com/eks/latest/userguide/cni-network-policy-configure.html`, read on
  2026-12-07) gives the configuration value `{"enableNetworkPolicy": "true"}`, the minimum add-on
  version `v1.14.0-eksbuild.3`, the minimum Linux kernel 5.10 with "If you're using the latest
  versions of the Amazon EKS optimized Amazon Linux ... AMIs ... they already have the required
  kernel version", the ports 8162 and 8163 of each node, the in-place update
  (`aws eks update-addon ... --configuration-values '{"enableNetworkPolicy": "true"}'`), the standard
  mode ("Until all of the policies are configured for the new pod, containers in the new pod will
  start with a default allow policy ... This is called standard mode") and the strict mode ("In
  strict mode, you must have a network policy for every endpoint that your pods need to access in
  your cluster. Note that this requirement applies to the CoreDNS pods.").
- **The Google documentation** (read on 2026-12-07) says "GKE Dataplane V2 is the recommended network
  plugin for all clusters and is default for Autopilot clusters"
  (`https://docs.cloud.google.com/kubernetes-engine/docs/how-to/network-policy`), "Kubernetes
  NetworkPolicy is always on in clusters with GKE Dataplane V2" and "The legacy dataplane for GKE is
  implemented using Calico" and "GKE Dataplane V2 can only be enabled when creating a new cluster.
  Existing clusters cannot be upgraded to use GKE Dataplane V2"
  (`https://docs.cloud.google.com/kubernetes-engine/docs/concepts/dataplane-v2`), and "Enabling
  network policy enforcement requires that your nodes be re-created" (the network policy page).
- **The baselines of the acceptance criteria.** Before the change,
  `grep -c 'datapath_provider *= *"ADVANCED_DATAPATH"' tf/modules/gcp-gke/main.tf`,
  `grep -cE 'enableNetworkPolicy"? *[=:] *"true"' tf/modules/aws-eks/main.tf`,
  `grep -c GCP-0056 tf/.trivyignore.yaml`, `grep -c 'GKE Dataplane V2'
  tf/modules/gcp-gke/README.md`, `grep -c 'deletion_protection.*false'
  tf/modules/gcp-gke/README.md` and `grep -c 'NetworkPolicy' tf/modules/aws-eks/README.md` each
  print `0`, so each one holds a value that the change must reach.

## Existing Tool Considered

GKE Dataplane V2, the network plugin of the maintained module
`terraform-google-modules/kubernetes-engine/google` 47.1.0 (Apache-2.0), and the network policy agent
of the Amazon VPC CNI (`https://github.com/aws/amazon-vpc-cni-k8s`, Apache-2.0, maintained, last
activity 2026-12-07, as the alternatives block of #459 records) cover the need. Each is the engine
that the cloud maintains and that the module already installs, so the change sets one input of each
maintained module and builds no code: it has no build cost and no component to keep. Trivy 0.77.0
(Apache-2.0, in use) proves the GKE part with GCP-0056; it has no EKS network policy rule, so the
OpenTofu job proves the EKS part. The change deletes no internal code and no test.

## Dependencies

None.
