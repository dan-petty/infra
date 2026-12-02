# Tasks

## 1. Data

Kind: data.

- [x] 1.1 Set `expired_at: 2027-01-02` for `GCP-0057` in `tf/.trivyignore.yaml` and date its comment
  - Verification: `trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' --tf-vars=tf/examples/gcp/gcp.tfvars.example tf/examples/gcp` exits 0
