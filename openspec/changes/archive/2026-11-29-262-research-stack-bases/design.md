# Design

## Decisions
- Keep `k8s/bases/searxng` and `k8s/bases/crawl4ai` as two separate bases with no hardcoded `metadata.namespace` so consumers compose them into any target namespace and override ingress client policies cleanly.
- Split NetworkPolicies into single-type (`Ingress` or `Egress`) objects because `kube-router` and `kube-linter` enforce single policy direction per manifest.
- Leave egress allowlists on the public perimeter using RFC 5737 / `0.0.0.0/0` minus private and link-local ranges (`169.254.0.0/16` covers the metadata address without triggering generic secret rules).

## Rejected alternatives
- Combining `searxng` and `crawl4ai` into a single `k8s/bases/research` base: rejected because consumers may enable one service independently and `k8s/bases/valkey` already sets the single-service base pattern in `k8s/bases/README.md`.
- Listing the single metadata host CIDR separately under `except:`: rejected because `.gitleaks.toml` flags bare host-style metadata IPs while `169.254.0.0/16` already excludes the full link-local block.
