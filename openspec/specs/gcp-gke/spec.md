# gcp-gke Specification

## Purpose

The module tf/modules/gcp-gke makes a regional GKE cluster in its own VPC network. This capability holds the network exposure of its nodes.

## Requirements

### Requirement: The cluster has private nodes
The module `tf/modules/gcp-gke` SHALL make a GKE cluster whose nodes have no public address, and SHALL keep the API endpoint public with the authorized networks.

#### Scenario: Trivy reports no GCP-0059 for the GCP example
- **WHEN** `trivy config --severity MEDIUM,HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' --tf-vars tf/examples/gcp/gcp.tfvars.example tf/examples/gcp` scans the example.
- **THEN** The output lists no GCP-0059 finding.

### Requirement: The private nodes have egress
The module `tf/modules/gcp-gke` SHALL make a Cloud router and a Cloud NAT in the VPC network of the cluster.

#### Scenario: The example validates with the private-node inputs
- **WHEN** `tofu init -backend=false` and then `tofu validate` run in `tf/examples/gcp`.
- **THEN** Both commands exit 0.
