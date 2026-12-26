## REMOVED Requirements

### Requirement: An update that is behind main gets new checks
**Reason**: `renovate/base.json` of infra only extends the preset of dan-petty/github-workflows (#477), and `tests/test-renovate-presets.sh` does not exist in infra.
**Migration**: None. dan-petty/github-workflows holds the preset and its test.
