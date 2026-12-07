# Tasks

## 1. Enable Azure CNI Overlay and Cilium in the AKS module

Kind: manifests. Reads: `tf/modules/azure-aks/main.tf`, `tf/modules/azure-aks/variables.tf`, `tf/examples/azure/variables.tf`. Changes: `tf/modules/azure-aks/main.tf`, `tf/modules/azure-aks/variables.tf`, `tf/examples/azure/variables.tf`.

- [x] 1.1 Set `network_plugin = "azure"`, `network_plugin_mode = "overlay"`, `network_dataplane = "cilium"`, `network_policy = "cilium"`, and `load_balancer_sku = "standard"` in `network_profile` of `tf/modules/azure-aks/main.tf`, with a comment naming Azure CNI Overlay, Cilium, and the AKS default pod CIDR `10.244.0.0/16`.
  - Verification: `$ grep -E 'network_(plugin|plugin_mode|dataplane|policy)' tf/modules/azure-aks/main.tf` prints the four lines with `azure`, `overlay`, `cilium`, and `cilium`.
- [x] 1.2 Update the `subnet_address_prefix` description in `tf/modules/azure-aks/variables.tf` and `tf/examples/azure/variables.tf` to say that the subnet holds the node addresses only.
  - Verification: `$ grep -n 'node addresses only' tf/modules/azure-aks/variables.tf tf/examples/azure/variables.tf` prints both lines.
- [x] 1.3 Run `tofu fmt -check -recursive tf/`, `tflint`, `tofu validate`, and `trivy config` for `tf/examples/azure`.
  - Verification: `$ tofu fmt -check -recursive tf/ && tflint --recursive --config "$PWD/.tflint.hcl" && tofu -chdir=tf/examples/azure init -backend=false && tofu -chdir=tf/examples/azure validate && trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' --tf-vars tf/examples/azure/azure.tfvars.example tf/examples/azure` exits 0.

## 2. Allowlist the AKS default pod CIDR in the private-data guard

Kind: data. Reads: `.gitleaks.toml`, `.github/workflows/ci.yml`, `tests/test-private-data-scan.sh`. Changes: `.gitleaks.toml`, `.github/workflows/ci.yml`, `tests/test-private-data-scan.sh`.

- [x] 2.1 Add `10.244.0.0/16` to the `private-ipv4` allowlist in `.gitleaks.toml`, pass `gitleaks-config: .gitleaks.toml` in `.github/workflows/ci.yml`, and add `aks-pod-cidr` and `aks-pod-address` cases to `tests/test-private-data-scan.sh`.
  - Verification: `$ tests/test-private-data-scan.sh && GITLEAKS_CONFIG=.gitleaks.toml scripts/private-data-scan.sh dir .` exits 0.

## 3. Document Overlay, Cilium, Trivy scope, and upgrades in README and commit body

Kind: documents. Reads: `tf/modules/azure-aks/README.md`. Changes: `tf/modules/azure-aks/README.md`, pull request body / commit body.

- [x] 3.1 Update `tf/modules/azure-aks/README.md` so the `subnet_address_prefix` input description says the subnet holds the node addresses only, the Behavior section names Azure CNI Overlay, the Cilium data plane, the Cilium network policy, the AKS default pod CIDR `10.244.0.0/16` (not overlapping `vnet_address_space`), and the Trivy `azapi_resource` limitation, and the Upgrade section documents the two-step upgrade for existing clusters.
  - Verification: `$ grep -c '10\.244\.0\.0/16' tf/modules/azure-aks/README.md` prints at least `1`.
- [x] 3.2 Update the pull request title and body (and single-commit message) to match `fix(security): enforce network policy with Cilium in the azure-aks module` and state the two update operations from `https://learn.microsoft.com/en-us/azure/aks/update-azure-cni` for existing clusters.
  - Verification: `$ git log -1 --format=%B` holds `https://learn.microsoft.com/en-us/azure/aks/update-azure-cni`.

## Workflow follow-up

- Pending an agent: after the merge, in a checkout of `origin/main`, run
  `tofu -chdir=tf/examples/azure init -backend=false && tofu -chdir=tf/examples/azure validate` and
  `tests/test-private-data-scan.sh`, and post one comment quoting the `network_profile` lines of
  `tf/modules/azure-aks/main.tf` at `origin/main` with line numbers and the exit status of each
  command.
