# azure-aks Specification

## Purpose

The module `tf/modules/azure-aks` makes an AKS cluster in its own resource group and virtual
network. This capability defines its Azure CNI Overlay and Cilium network policy configuration and
the corresponding private-data guard allowlist entry.

## Requirements

### Requirement: The AKS cluster enforces Kubernetes NetworkPolicy with Cilium on Overlay
The module `tf/modules/azure-aks` SHALL set `network_plugin = "azure"`,
`network_plugin_mode = "overlay"`, `network_dataplane = "cilium"`, `network_policy = "cilium"`, and
`load_balancer_sku = "standard"` in `network_profile`, using the AKS default pod CIDR
`10.244.0.0/16`, so the cluster enforces Kubernetes `NetworkPolicy` objects of its workloads.

#### Scenario: OpenTofu validates the module through its example
- **WHEN** `tofu -chdir=tf/examples/azure init -backend=false` and then `tofu -chdir=tf/examples/azure validate` run
- **THEN** both commands exit 0 and the validate output reports no error

#### Scenario: The trivy config scan of the example reports no finding
- **WHEN** `trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' --tf-vars tf/examples/azure/azure.tfvars.example tf/examples/azure` runs
- **THEN** the command exits 0

### Requirement: The private-data guard admits the AKS default pod CIDR
The private-data guard that infra runs SHALL admit the exact AKS default pod CIDR `10.244.0.0/16` and
SHALL refuse a host or pod address within `10.0.0.0/8`. The shared rules of dan-petty/github-workflows
hold this exception.

#### Scenario: Private-data guard tests pass for the AKS default pod CIDR
- **WHEN** `../github-workflows/tests/test-private-data-scan.sh` runs at the tag of the pin of `ci.yml`
- **THEN** the `aks-overlay-pod-cidr` case exits 0, the `aks-overlay-pod-host` case exits 1, and all cases pass
