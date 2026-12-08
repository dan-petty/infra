## ADDED Requirements

### Requirement: The GKE cluster enforces the Kubernetes NetworkPolicy
The module `tf/modules/gcp-gke` SHALL set `datapath_provider = "ADVANCED_DATAPATH"` on its `gke`
module call, so that the cluster runs GKE Dataplane V2 and enforces each Kubernetes `NetworkPolicy`
object of its workloads, and SHALL keep `network_policy` at the default `false` of the upstream
submodule.

#### Scenario: Trivy reports no GCP-0056 for the GCP example
- **WHEN** `trivy config --format json --tf-vars tf/examples/gcp/gcp.tfvars.example tf/examples/gcp | jq '[.Results[]?.Misconfigurations[]? | select(.ID=="GCP-0056")] | length'` runs with trivy 0.77.0
- **THEN** the command prints `0`, where the same command printed `1` before the change

#### Scenario: OpenTofu validates the GCP example
- **WHEN** `tofu -chdir=tf/examples/gcp init -backend=false` and then `tofu -chdir=tf/examples/gcp validate` run
- **THEN** both commands exit 0 and the validate output reports no error

### Requirement: The GCP-0056 fix needs no ignore entry
The module `tf/modules/gcp-gke` SHALL clear GCP-0056 in its own HCL, and `tf/.trivyignore.yaml`
SHALL hold no GCP-0056 entry, because the gap is real and the fix is supported.

#### Scenario: The trivy scan of the example passes with an empty ignore file
- **WHEN** `trivy config --ignorefile "$(mktemp)" --format json --tf-vars tf/examples/gcp/gcp.tfvars.example tf/examples/gcp | jq '[.Results[]?.Misconfigurations[]? | select(.ID=="GCP-0056")] | length'` runs with trivy 0.77.0
- **THEN** the command prints `0`, so no entry of an ignore file hides the finding
