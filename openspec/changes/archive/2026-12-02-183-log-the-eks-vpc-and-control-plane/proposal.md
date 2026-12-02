# Proposal

## Why

`trivy config` 0.77.0 on `tf/examples/aws` reports AWS-0178 (MEDIUM): the VPC has no flow logs. It also reports AWS-0038 (MEDIUM) twice: the control plane logs `controllerManager` and `scheduler` are off. The module `tf/modules/aws-eks` uses the maintained modules `terraform-aws-modules/vpc/aws` and `terraform-aws-modules/eks/aws`. Both have inputs for these logs. The infra check fails on HIGH and CRITICAL only, so this work is optional hardening.

## What Changes

- Enable VPC flow logs of all traffic in the `vpc` module call, with a log group and an IAM role that the module creates.
- Enable all five control plane log types in the `eks` module call.
- Add the input `log_retention_in_days` with the default 90. The VPC module sets no retention by default, so its log group would keep logs for ever. The input bounds the cost of both log groups.
- Document the input, the logs and the cost in `tf/modules/aws-eks/README.md`.
- Add no entry to `tf/.trivyignore.yaml`.

## Capabilities

### New Capabilities

- `terraform-aws-eks`: The logs of the AWS EKS module

### Modified Capabilities

None.

## Impact

- Code: `tf/modules/aws-eks/main.tf`, `tf/modules/aws-eks/variables.tf`
- Documents: `tf/modules/aws-eks/README.md`
- Cost: CloudWatch charges for the ingest and the storage of the logs. The cost grows with the traffic of the VPC and with the days of retention.

## Existing Tool Considered

`terraform-aws-modules/vpc/aws` 6.9.0 and `terraform-aws-modules/eks/aws` 21.30.2 (both Apache-2.0, in use) have the inputs. Trivy 0.77.0 runs the check. The change builds no code.

## Dependencies

None.
