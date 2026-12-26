## REMOVED Requirements

### Requirement: The copier update has its own branch
**Reason**: `renovate/base.json` of infra only extends the preset of dan-petty/github-workflows (#477), and `tests/test-renovate-presets.sh` does not exist in infra.
**Migration**: None. dan-petty/github-workflows holds the preset and its test.

### Requirement: Renovate leaves the template callers to the copier update
**Reason**: `renovate/base.json` of infra only extends the preset of dan-petty/github-workflows (#477), and `tests/test-renovate-presets.sh` does not exist in infra.
**Migration**: None. dan-petty/github-workflows holds the preset and its test.

### Requirement: The copier update has one branch with the newest release
**Reason**: `renovate/base.json` of infra only extends the preset of dan-petty/github-workflows (#477), and `tests/test-renovate-presets.sh` does not exist in infra.
**Migration**: None. dan-petty/github-workflows holds the preset and its test.

### Requirement: Non-template callers of dan-petty/github-workflows stay on one branch
**Reason**: `renovate/base.json` of infra only extends the preset of dan-petty/github-workflows (#477), and `tests/test-renovate-presets.sh` does not exist in infra.
**Migration**: None. dan-petty/github-workflows holds the preset and its test.

### Requirement: Renovate leaves the workflows and the template of infra alone
**Reason**: `renovate/base.json` of infra only extends the preset of dan-petty/github-workflows (#477), and `tests/test-renovate-presets.sh` does not exist in infra.
**Migration**: None. dan-petty/github-workflows holds the preset and its test.
