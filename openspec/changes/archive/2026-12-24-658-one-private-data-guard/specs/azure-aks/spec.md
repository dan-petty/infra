## MODIFIED Requirements

### Requirement: The private-data guard admits the AKS default pod CIDR
The private-data guard that infra runs SHALL admit the exact AKS default pod CIDR `10.244.0.0/16` and
SHALL refuse a host or pod address within `10.0.0.0/8`. The shared rules of dan-petty/github-workflows
hold this exception.

#### Scenario: Private-data guard tests pass for the AKS default pod CIDR
- **WHEN** `../github-workflows/tests/test-private-data-scan.sh` runs at the tag of the pin of `ci.yml`
- **THEN** the `aks-overlay-pod-cidr` case exits 0, the `aks-overlay-pod-host` case exits 1, and all cases pass
