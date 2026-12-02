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
