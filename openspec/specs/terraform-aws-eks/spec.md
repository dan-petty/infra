# terraform-aws-eks Specification

## Purpose

The module tf/modules/aws-eks makes an EKS cluster in its own VPC. This capability holds the logs of the VPC and of the control plane.

## Requirements

### Requirement: The AWS EKS module logs the VPC and the control plane
The module `tf/modules/aws-eks` SHALL enable VPC flow logs of all traffic to CloudWatch Logs, SHALL enable the control plane log types `api`, `audit`, `authenticator`, `controllerManager` and `scheduler`, and SHALL keep each log group for `log_retention_in_days` days.

#### Scenario: Trivy reports no log finding
- **WHEN** `trivy config` runs on `tf/examples/aws` with `tf/.trivyignore.yaml`
- **THEN** the output shows no AWS-0178 and no AWS-0038 finding

#### Scenario: OpenTofu validates the example
- **WHEN** `tofu -chdir=tf/examples/aws init -backend=false` and `tofu -chdir=tf/examples/aws validate` run
- **THEN** both commands exit 0

### Requirement: The vpc-cni add-on enforces the Kubernetes NetworkPolicy
The module `tf/modules/aws-eks` SHALL set
`configuration_values = jsonencode({ enableNetworkPolicy = "true" })` on the `vpc-cni` add-on that it
gives the EKS module, so that the network policy agent of the Amazon VPC CNI enforces each Kubernetes
`NetworkPolicy` object of the workloads, and SHALL leave the enforcing mode of the agent at its
standard mode.

#### Scenario: OpenTofu validates the AWS example
- **WHEN** `tofu -chdir=tf/examples/aws init -backend=false` and then `tofu -chdir=tf/examples/aws validate` run
- **THEN** both commands exit 0 and the validate output ends with "Success! The configuration is valid.", which type-checks `configuration_values` as the string of the `addons` object type of the EKS module

#### Scenario: The trivy config scan of the AWS example reports no finding
- **WHEN** `trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' --tf-vars tf/examples/aws/aws.tfvars.example tf/examples/aws` runs with trivy 0.77.0
- **THEN** the command exits 0, so the change adds no finding to the example
