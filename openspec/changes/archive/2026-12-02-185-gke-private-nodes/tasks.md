# Tasks

## 1. The cluster has private nodes and egress

Kind: other.

- [x] 1.1 Use the submodule `modules/private-cluster`, set `enable_private_nodes` and `enable_private_endpoint`, and add the input `master_ipv4_cidr_block` in `tf/modules/gcp-gke`, `tf/examples/gcp` and `tf/examples/gcp/gcp.tfvars.example`
  - Verification: `$ trivy config --severity MEDIUM,HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' --tf-vars tf/examples/gcp/gcp.tfvars.example tf/examples/gcp` lists no GCP-0059
- [x] 1.2 Add the Cloud router and the Cloud NAT with the module `terraform-google-modules/cloud-router/google`
  - Verification: `$ tofu validate` in `tf/examples/gcp` exits 0
- [x] 1.3 Point the GCP-0057 judgment of `tf/.trivyignore.yaml` at the file of the submodule
  - Verification: `$ trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' --tf-vars tf/examples/gcp/gcp.tfvars.example tf/examples/gcp` exits 0
- [x] 1.4 Update the README of the module: modules, input, behavior and the upgrade warning

## Workflow follow-up

- Pending a person: before the first `tofu apply` on an existing cluster, read the plan for a node pool or cluster replacement.
