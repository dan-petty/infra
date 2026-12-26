## REMOVED Requirements

### Requirement: The title of an image update names the image in short form
**Reason**: `renovate/base.json` of infra only extends the preset of dan-petty/github-workflows (#477), and `tests/test-renovate-presets.sh` does not exist in infra.
**Migration**: None. dan-petty/github-workflows holds the preset and its test.

### Requirement: The title of an infra pin names dan-petty/infra
**Reason**: `renovate/base.json` of infra only extends the preset of dan-petty/github-workflows (#477), and `tests/test-renovate-presets.sh` does not exist in infra.
**Migration**: None. dan-petty/github-workflows holds the preset and its test.

### Requirement: The title of a pin of dan-petty/github-workflows names the repository
**Reason**: `renovate/base.json` of infra only extends the preset of dan-petty/github-workflows (#477), and `tests/test-renovate-presets.sh` does not exist in infra.
**Migration**: None. dan-petty/github-workflows holds the preset and its test.

### Requirement: The title of a Docker Hub image update names the full image
**Reason**: `renovate/base.json` of infra only extends the preset of dan-petty/github-workflows (#477), and `tests/test-renovate-presets.sh` does not exist in infra.
**Migration**: None. dan-petty/github-workflows holds the preset and its test.

### Requirement: The k8s preset gives a base image update the fix prefix
**Reason**: `renovate/k8s.json` of infra only extends the preset of dan-petty/github-workflows (#477), and `tests/test-renovate-presets.sh` does not exist in infra.
**Migration**: None. dan-petty/github-workflows holds the preset and its test.

### Requirement: Pending a person after the merge
**Reason**: The step is done: #440 updated an image under `k8s/bases/` with the prefix `fix(deps):`, and the release v0.36.3 holds it.
**Migration**: None.
