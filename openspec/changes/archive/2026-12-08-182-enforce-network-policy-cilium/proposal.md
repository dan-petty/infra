# Proposal

## Why

The `network_profile` that `tf/modules/azure-aks` gives its AKS cluster sets
`network_plugin = "azure"` and `load_balancer_sku = "standard"`, with no `network_plugin_mode`, no
`network_dataplane`, and no `network_policy` (#182). Without a network policy engine, AKS ignores
every Kubernetes `NetworkPolicy` object (so consumers deploying `k8s/components/default-perimeter` or
`k8s/components/argocd-networkpolicy` get no enforcement), and without `network_plugin_mode`, AKS
uses the legacy Azure CNI Node Subnet mode. The original Trivy alert AZU-0043 on `tf/azure/main.tf`
in `dan-petty/devops-cli` is fixed since `tf/azure` moved here, and this repository has no open code
scanning alert, while the enforcement gap remains in `tf/modules/azure-aks`.

## What Changes

- `tf/modules/azure-aks/main.tf`: set `network_plugin_mode = "overlay"`,
  `network_dataplane = "cilium"`, and `network_policy = "cilium"` next to `network_plugin = "azure"`
  and `load_balancer_sku = "standard"` in `network_profile` of `module "aks"`, keeping the AKS
  default pod CIDR `10.244.0.0/16`.
- `tf/modules/azure-aks/variables.tf` and `tf/examples/azure/variables.tf`: update the description of
  `subnet_address_prefix` to state that the subnet holds the node addresses only.
- `tf/modules/azure-aks/README.md`: update `subnet_address_prefix` in the Inputs table, update the
  Behavior section (Azure CNI Overlay, Cilium data plane, Cilium network policy, default pod CIDR
  `10.244.0.0/16` not overlapping `vnet_address_space`, and the fact that Trivy does not check the
  `azapi_resource` cluster), and document the two-step upgrade for existing clusters.
- `.gitleaks.toml`, `.github/workflows/ci.yml`, and `tests/test-private-data-scan.sh`: allowlist
  `10.244.0.0/16` (the AKS default pod CIDR) in `private-ipv4`, matching the k3s defaults
  `10.42.0.0/16` and `10.43.0.0/16`, and pass `gitleaks-config: .gitleaks.toml` in the `private-data`
  job of `.github/workflows/ci.yml`, so the module docs and comments can name the CIDR without
  failing the private-data guard in CI.
- The pull request / commit body states that an existing cluster cannot apply this change in one
  operation and requires the two separate AKS update operations (IPAM mode and data plane) that
  reimage the node pools.
- No new module input, no `tf/.trivyignore.yaml` entry, and no HCL-reading test are added.
- The change fits one pull request.

## Capabilities

### New Capabilities

- `azure-aks`: Azure CNI Overlay networking with Cilium network policy enforcement in
  `tf/modules/azure-aks` and private-data guard allowlist coverage for the AKS default pod CIDR.

### Modified Capabilities

None.

## Impact

- Code and config: `tf/modules/azure-aks/main.tf`, `tf/modules/azure-aks/variables.tf`,
  `tf/examples/azure/variables.tf`, `.gitleaks.toml`, `.github/workflows/ci.yml`
- Documents: `tf/modules/azure-aks/README.md`
- Tests: `tests/test-private-data-scan.sh`
- Consumers: new clusters enforce Kubernetes `NetworkPolicy` with Cilium on Azure CNI Overlay and
  must not overlap `vnet_address_space` with `10.244.0.0/16`. Clusters created with an earlier
  release require two separate AKS update operations (IPAM mode then data plane), and the overlay
  change cannot be reversed.

## Feasibility

Confirmed against the real tree, pinned upstream module, and local tools:

- **Upstream module schema and validation.** `tf/examples/azure` initializes
  `Azure/avm-res-containerservice-managedcluster/azurerm` 0.9.0, whose `variables.tf:1015-1019`
  declares `network_dataplane`, `network_plugin`, `network_plugin_mode`, and `network_policy`, whose
  validations at `variables.tf:1095-1112` admit `"azure"`, `"overlay"`, and `"cilium"`, and whose
  `locals.network_profile.tf:68-72` maps them into the `azapi_resource` request body.
- **Trivy coverage limit.** Trivy 0.77.0 AKS rules inspect `azurerm_kubernetes_cluster`, not
  `azapi_resource`. Running `trivy config --include-non-failures --tf-vars
  tf/examples/azure/azure.tfvars.example tf/examples/azure` reports 0 failures and no AZU-0040 to
  AZU-0043 result, so `tofu validate` and `tflint` validate the module settings.
- **Private-data guard.** Scanning text with `10.244.0.0/16` triggers `private-ipv4` in
  `.gitleaks.toml` unless `10.244.0.0/16` is allowlisted alongside `10.42.0.0/16` and `10.43.0.0/16`.

## Existing Tool Considered

OpenTofu (`tofu validate`, `tofu fmt`), `tflint`, Trivy (Apache-2.0, in use), and gitleaks
(`.gitleaks.toml`, in use) cover validation and scanning. The cluster is configured through the
existing `Azure/avm-res-containerservice-managedcluster/azurerm` 0.9.0 module (MIT, in use). The
change builds no new tool and deletes no internal code.
