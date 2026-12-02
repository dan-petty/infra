# Proposal: private nodes for the GKE module

## Why
Trivy `config` reports GCP-0059 (MEDIUM) for the example `tf/examples/gcp`: the cluster of the module `tf/modules/gcp-gke` has no private nodes (#185). The nodes have public addresses, so each node is open to the internet at the network layer. The OpenTofu job fails only on HIGH and CRITICAL findings, so this is optional hardening. It fixes the finding at its source. The EKS module already runs private nodes behind a NAT gateway.

## What Changes
- `tf/modules/gcp-gke/main.tf`: the GKE module call uses the submodule `modules/private-cluster` of the same module and version. It sets `enable_private_nodes = true` and `enable_private_endpoint = false`. The API endpoint stays public, limited by the authorized networks.
- `tf/modules/gcp-gke/main.tf`: a module `cloud_router` (`terraform-google-modules/cloud-router/google` 9.1.0) makes a Cloud router and a Cloud NAT in the VPC network, so the private nodes keep egress.
- The new input `master_ipv4_cidr_block` (default `null`) sets the control plane range. The module, the example, `gcp.tfvars.example` and the module README have it.
- `tf/.trivyignore.yaml`: the existing judgment of the false finding GCP-0057 (#251) names the new file path of the submodule. The submodule moves the file that holds the finding. This adds no entry and keeps the date.

## Capabilities
### New Capabilities
- `gcp-gke`: the GKE module makes a cluster with private nodes and gives them egress.

## Impact
- Node pool replacement risk: a cluster that an earlier release made has public nodes. Private nodes change the network settings of the cluster and of the node pool, and the provider can replace the node pool, which drains and recreates each node, or the cluster. A consumer reads `tofu plan` before `tofu apply`. The module README has the warning.
- The nodes lose their public addresses. A workload that depended on a node address for inbound traffic stops, and egress goes through the Cloud NAT address.
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-02 with trivy 0.77.0: `trivy config` on `tf/examples/gcp` reported GCP-0059 before the change and reports no GCP-0059 after it. The submodule `modules/private-cluster` of `terraform-google-modules/kubernetes-engine/google` 47.1.0 has the inputs `enable_private_nodes`, `enable_private_endpoint` and `master_ipv4_cidr_block`. The root module of the same package has none of them. The module 47.1.0 sets `master_ipv4_cidr_block` to `null` by default (upgrade note of v35.0).

## Existing Tool Considered
The maintained modules `terraform-google-modules/kubernetes-engine/google` (private-cluster submodule) and `terraform-google-modules/cloud-router/google` (both Apache-2.0) cover the need. Trivy 0.77.0 detects the finding. The change builds no code and deletes no code.
