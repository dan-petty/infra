## REMOVED Requirements

### Requirement: Renovate leaves required_version to the OpenTofu version
**Reason**: `renovate/base.json` of infra only extends the preset of dan-petty/github-workflows (#477), and `tests/test-renovate-presets.sh` does not exist in infra. The root `tf/github/dan-petty`, whose OpenTofu pin is the limit, does not exist in infra either.
**Migration**: None. dan-petty/github-workflows holds the preset and its test.
