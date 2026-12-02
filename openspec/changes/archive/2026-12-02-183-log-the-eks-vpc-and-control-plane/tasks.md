# Tasks

## 1. Enable the logs

- [x] 1.1 Enable VPC flow logs and the five control plane log types in `tf/modules/aws-eks/main.tf`, and add the input `log_retention_in_days` in `tf/modules/aws-eks/variables.tf`
  - Verification: `trivy config --severity LOW,MEDIUM,HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' --tf-vars tf/examples/aws/aws.tfvars.example tf/examples/aws` shows no finding
- [x] 1.2 Document the input, the logs and the cost in `tf/modules/aws-eks/README.md`
  - Verification: `tofu fmt -check -recursive tf/` and `tofu -chdir=tf/examples/aws validate` pass
