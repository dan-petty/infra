# Design

## Context

See `proposal.md` for the motivation and the probes of the premise.

- `tf/modules/gcp-gke/main.tf` calls `terraform-google-modules/kubernetes-engine/google//modules/private-cluster`
  47.1.0 and sets neither `datapath_provider` nor `network_policy`, so the submodule keeps
  `"DATAPATH_PROVIDER_UNSPECIFIED"` (the IPTables-based kube-proxy) and `network_policy = false`.
- `tf/modules/aws-eks/main.tf` calls `terraform-aws-modules/eks/aws` 21.30.2 with
  `addons = { coredns = {}, kube-proxy = {}, vpc-cni = { before_compute = true } }`, so the `vpc-cni`
  add-on keeps the network policy feature off.
- Both modules are thin wrappers: each keeps no resource of its own, and each value that a cloud
  fixes lives in the wrapper, not in an input. `tf/examples/gcp` and `tf/examples/aws` are the
  fixtures that the OpenTofu job validates, and the project asserts a module value with a validator
  command, not with a test that reads the HCL.
- The OpenTofu job fails on a trivy finding of HIGH or CRITICAL only, so GCP-0056 (MEDIUM) never
  failed the job; a fix that the rule cannot see must be proven by `tofu validate`.

## Goals / Non-Goals

**Goals:**

- Each module makes a cluster that enforces the Kubernetes `NetworkPolicy` objects of its workloads,
  through the engine that the cloud maintains and that the module already installs.
- No new component, no new input, and no entry of `tf/.trivyignore.yaml`.
- The replacement of a GKE cluster of an earlier release, and its stop on `deletion_protection`, are
  written where a consumer reads them.

**Non-Goals:**

- `tf/modules/azure-aks`, which #182 holds.
- The `NetworkPolicy` objects of a consumer: the modules enforce them, and no module ships one.
- A live cluster: the change is proven by the scan, `tofu validate` and the documentation of each
  cloud, and no credential of GCP or AWS is used.
- A mode or an engine that a consumer must choose: the modules fix the engine of each cloud.

## Decisions

- **GKE Dataplane V2, fixed in the module.** The `gke` module call gets
  `datapath_provider = "ADVANCED_DATAPATH"` next to `master_authorized_networks`, with a comment that
  names GCP-0056 as the neighbouring comments name their findings. The submodule 47.1.0 declares the
  input with the default `"DATAPATH_PROVIDER_UNSPECIFIED"` and passes it to `google_container_cluster`
  (`modules/private-cluster/variables.tf:117-121`, `cluster.tf:414`). `network_policy` stays at
  `false`, because Dataplane V2 and the Calico add-on conflict: `modules/safer-cluster/main.tf` of the
  same package sets `network_policy = var.datapath_provider == "ADVANCED_DATAPATH" ? false : true`.
- **The trivy rule clears both engines, so the documentation decides.** The `deny` of
  `policies/cloud/policies/google/gke/enable_network_policy.rego` (trivy 0.77.0) skips a cluster with
  `datapathprovider.value == "ADVANCED_DATAPATH"` as well as one with `networkpolicy.enabled`. The
  choice of Dataplane V2 therefore rests on the Google documentation ("GKE Dataplane V2 is the
  recommended network plugin for all clusters"), on its "Kubernetes NetworkPolicy is always on in
  clusters with GKE Dataplane V2", and on the upstream `safer-cluster`, which defaults to the same
  plugin.
- **Rejected: `network_policy = true` on GKE (the Calico add-on).** It clears GCP-0056 by the rule
  above, but Google calls Calico the legacy dataplane, the network policy page says that "Enabling
  network policy enforcement requires that your nodes be re-created", and the module would install
  and keep a second add-on next to the dataplane. The upstream `safer-cluster` turns the add-on off
  when Dataplane V2 is on, so the module follows it.
- **Rejected: a GCP-0056 entry in `tf/.trivyignore.yaml`.** The gap is real and a supported fix
  exists; the file holds one accepted risk and one false finding, and each entry expires and needs
  the owner's decision.
- **Rejected: a new input for the datapath provider.** With the legacy default the gap stays open for
  each consumer that leaves the input unset; with the Dataplane V2 default it adds an input and a
  README row for a value that no consumer sets, and the module holds no value of one environment.
- **The network policy agent of the Amazon VPC CNI, through the add-on configuration.** The
  `vpc-cni` add-on of the EKS module gets
  `configuration_values = jsonencode({ enableNetworkPolicy = "true" })` next to `before_compute`. The
  EKS module 21.30.2 types `configuration_values` as an optional string of each `addons` object
  (`variables.tf:696`) and passes it to `aws_eks_addon.before_compute` (`main.tf:892`), and
  `most_recent` defaults to `true`, so the add-on takes the newest version, which meets the minimum
  `v1.14.0-eksbuild.3`. The value is the exact JSON object of the AWS page.
- **Rejected: Calico or Cilium on EKS.** Each one is a second component that the module must install,
  version and keep next to the CNI, and the CNI already carries the agent.
- **Rejected: `NETWORK_POLICY_ENFORCING_MODE=strict`.** Strict mode gives each new Pod a default deny
  policy, and then "you must have a network policy for every endpoint that your pods need to access in
  your cluster. Note that this requirement applies to the CoreDNS pods." That default deny belongs to
  the consumer, so the module sets the key not at all and the agent keeps the standard mode.
- **Proven by validators, not by a test that reads the file.** GCP-0056 is a trivy check of the
  example, and `tofu validate` type-checks the `addons` object of the EKS module. `openspec/config.yaml`
  refuses a test that reads a value of a config file, and #459 records the project rule that no test
  asserts a configuration value of a module, so the tasks carry the trivy and OpenTofu commands of the
  OpenTofu job.
- **Rejected: a `tofu test` run with `mock_provider`.** The two harnesses of the repository
  (`tf/modules/github-repository/github-repository.tftest.hcl` and
  `tf/github/dan-petty/tests/repositories.tftest.hcl`) mock the `github` provider and assert the
  planned values of a module of their own; a mocked `google` or `aws` plan of a whole cluster module
  would assert the same value that the HCL states, which is the test that #459 excludes, and it would
  plan the resources of two upstream modules that the mock does not shape.
- **The upgrade facts in the README and the pull request body.** `datapath_provider` is `ForceNew` in
  the Google provider v8.12.0 (line 2489 of `resource_container_cluster.go`), and the provider stops
  the destroy with "Cannot destroy cluster because deletion_protection is set to true" (line 5395)
  while the module default is `true`. The section Upgrade of an existing cluster of the module README
  says both, and the pull request body repeats them, because the squash merge writes the pull request
  body into the commit body (`github/repository.yaml`).

## Risks / Trade-offs

- **The GKE cluster of an existing consumer is replaced** → the module README and the pull request
  body say so; a consumer reads `tofu plan`, sets `deletion_protection = false`, and expects the
  workloads to come back from its own manifests. A rollback is the earlier release of the module,
  which makes a cluster on the legacy dataplane again.
- **The apply stops until `deletion_protection` is `false`** → the README names the exact provider
  message, so the stop reads as a step of the upgrade and not as a fault of the module.
- **The EKS agent needs CNI `v1.14.0-eksbuild.3` or later and Linux kernel 5.10 on each node** → the
  module takes the newest add-on version, and the latest EKS optimized Amazon Linux and Bottlerocket
  AMIs meet the kernel; the module README says both, so a consumer with its own AMI checks
  `uname -r`.
- **The agent uses ports 8162 and 8163 on each node** for metrics and health probes, and a workload
  on either port fails to run → the module README names the two ports.
- **Standard mode allows traffic until the policies of a new Pod are programmed** → this is the AWS
  default, the window is the time of the Pod start, and strict mode stays a consumer choice.
- **Dataplane V2 replaces kube-proxy for the Services and limits the endpoints to 260,000** → the
  module sets no `kube_proxy_config`, and a cluster of the module stays well below the limit; the
  README does not claim a setting that the module does not make.
- **The OpenTofu job does not show GCP-0056 today** (it fails on HIGH and CRITICAL only) → the spec
  scenario names the exact `--format json` command with the `jq` count, so the finding stays visible
  to the review even where the job does not fail on it.

## Migration Plan

- GCP: `tofu plan` shows the replacement of the cluster. A consumer sets `deletion_protection =
  false`, runs `tofu apply`, and re-applies its manifests; the node pool is new, so each node is new.
  A consumer that cannot replace the cluster stays on the earlier release of the module.
- EKS: `tofu apply` updates the `vpc-cni` add-on in place (`resolve_conflicts_on_update` defaults to
  `OVERWRITE`), and each `aws-node` Pod gets a second container. A rollback is the earlier release of
  the module, which sets the add-on configuration value back.
- No rollback step needs a credential of GCP or AWS in this repository: the module is released, and
  the consumer applies it.

## Open Questions

- Whether the nodes of a consumer meet the kernel 5.10 minimum of the agent: the module cannot read
  the kernel of a node, so a consumer with its own AMI checks `uname -r` before it applies. The
  answer changes no requirement and no task of this change.
