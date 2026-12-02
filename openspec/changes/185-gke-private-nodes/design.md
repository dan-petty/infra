# Design

## Decisions

- **Use the submodule `modules/private-cluster` of the GKE module.**: The root module of `terraform-google-modules/kubernetes-engine/google` 47.1.0 has no input `enable_private_nodes`, and its `cluster.tf` has no `private_cluster_config` block. The submodule has the input, with the same package and version.
- **Keep the API endpoint public.**: `enable_private_endpoint = false` keeps `master_authorized_networks` (GCP-0061) as the access control, so the operators still reach the API server without a bastion.
- **Make the Cloud NAT with `terraform-google-modules/cloud-router/google` 9.1.0.**: The module is maintained, Apache-2.0, and has a `nats` input. The NAT uses the defaults of the module: automatic addresses and all ranges of all subnets.
- **Give `master_ipv4_cidr_block` a default of `null`.**: The GKE module 47.1.0 uses `null` as its default, and a consumer that peers the VPC network sets a range. The module holds no private address.
- **Change the path of the existing GCP-0057 judgment and add no entry.**: Trivy reports the false finding in `terraform-google-modules/kubernetes-engine/google/modules/private-cluster/modules/private-cluster/cluster.tf` now. Without the new path the HIGH finding fails the OpenTofu job. The reason, the date and the issue (#251) stay the same.

## Rejected alternatives

- **Set `enable_private_nodes` in the `network_config` of the node pool only.**: The root module reads that key per node pool, but GCP-0059 reads `private_cluster_config` of the cluster, which the root module never sets, so the finding stays.
- **Add a `.trivyignore.yaml` entry for GCP-0059.**: The finding is true for this template, and a fix exists.
- **Dismiss the alert.**: No guard makes the finding false.
- **Write `google_compute_router` and `google_compute_router_nat` resources.**: The maintained cloud-router module covers them, and the module has no resource of its own.

## Security

Nodes lose their public addresses, which removes direct inbound exposure. Egress still leaves through the Cloud NAT. The authorized networks keep limiting the API server. The change adds no secret and no private address.
