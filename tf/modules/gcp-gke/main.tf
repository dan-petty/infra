# A regional GKE cluster with private nodes in its own VPC network: a thin wrapper of the
# maintained modules terraform-google-modules/network/google,
# terraform-google-modules/cloud-router/google and
# terraform-google-modules/kubernetes-engine/google (submodule private-cluster). The wrapper maps
# the inputs of the devops-cli stub tf/gcp onto the inputs of the modules (README.md, "Inputs").
locals {
  subnet_name         = "${var.cluster_name}-subnet"
  pods_range_name     = "k8s-pod-range"
  services_range_name = "k8s-service-range"
}

module "network" {
  source  = "terraform-google-modules/network/google"
  version = "18.3.1"

  project_id   = var.project_id
  network_name = var.network_name

  subnets = [
    {
      subnet_name   = local.subnet_name
      subnet_ip     = var.subnet_cidr
      subnet_region = var.region
    },
  ]

  secondary_ranges = {
    (local.subnet_name) = [
      {
        range_name    = local.pods_range_name
        ip_cidr_range = var.pods_cidr
      },
      {
        range_name    = local.services_range_name
        ip_cidr_range = var.services_cidr
      },
    ]
  }
}

# The private nodes have no public address. A Cloud NAT gives them egress to the internet, such as
# to pull images from a public registry.
module "cloud_router" {
  source  = "terraform-google-modules/cloud-router/google"
  version = "9.1.0"

  project_id = var.project_id
  name       = "${var.cluster_name}-router"
  network    = module.network.network_name
  region     = var.region

  nats = [
    {
      name = "${var.cluster_name}-nat"
    },
  ]
}

# The module makes the service account of the nodes with the roles of logging and monitoring, and
# turns on Workload Identity (identity_namespace) and the GKE metadata server on the nodes, as in
# the devops-cli stub.
module "gke" {
  source  = "terraform-google-modules/kubernetes-engine/google//modules/private-cluster"
  version = "47.1.0"

  project_id = var.project_id
  name       = var.cluster_name
  regional   = true
  region     = var.region

  network           = module.network.network_name
  subnetwork        = module.network.subnets_names[0]
  ip_range_pods     = local.pods_range_name
  ip_range_services = local.services_range_name

  # Private nodes (Trivy GCP-0059). The API endpoint stays public, limited by the authorized
  # networks below.
  enable_private_nodes    = true
  enable_private_endpoint = false
  master_ipv4_cidr_block  = var.master_ipv4_cidr_block

  deletion_protection      = var.deletion_protection
  remove_default_node_pool = true
  cluster_resource_labels  = var.labels

  # Only these ranges can connect to the API server (Trivy GCP-0061), as the AKS module does for
  # Trivy AZU-0041 (devops-cli#5767).
  master_authorized_networks = [
    for cidr in var.api_server_authorized_ip_ranges : {
      cidr_block   = cidr
      display_name = cidr
    }
  ]

  # GKE Dataplane V2 always enforces the Kubernetes NetworkPolicy objects of the workloads (trivy
  # GCP-0056). It replaces the legacy Calico dataplane, so network_policy stays at its default false.
  datapath_provider = "ADVANCED_DATAPATH"

  node_pools = [
    {
      name               = "${var.cluster_name}-node-pool"
      machine_type       = var.machine_type
      autoscaling        = true
      initial_node_count = var.node_count
      min_count          = var.min_node_count
      max_count          = var.max_node_count
      preemptible        = false
      # The GKE metadata server hides the metadata of the node from the Pods (Trivy GCP-0057).
      node_metadata = "GKE_METADATA"
    },
  ]

  node_pools_labels = {
    all = var.labels
  }
}
