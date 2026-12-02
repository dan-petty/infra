# Design

## Decisions

- **Fix the Terraform.**: The modules have the inputs, and a code fix clears the findings from each future scan.
- **Send the flow logs to CloudWatch Logs.**: The module creates the log group and the IAM role, so no extra resource is needed.
- **Enable all five control plane log types.**: The default of the EKS module enables three. Trivy reports the two that are off.
- **Add the input `log_retention_in_days`, default 90.**: 90 days is the default of the EKS module. The same value for the VPC log group stops logs that never expire.

## Rejected alternatives

- **Dismiss the alerts or add `tf/.trivyignore.yaml` entries.**: The findings are real gaps, and an ignore hides them.
- **Send the flow logs to S3 or Kinesis Data Firehose.**: Each needs extra resources.
- **Keep the module default of no retention for the VPC log group.**: The log group grows with no limit.

## Security

The logs add an audit trail. No trust boundary moves. The IAM role of the flow logs is the role that the VPC module creates.
