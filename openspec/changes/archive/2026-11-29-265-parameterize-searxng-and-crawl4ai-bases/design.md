# Design

## Decisions
- Use `configMapGenerator` (`name: searxng-settings`) without `disableNameSuffixHash` so Kustomize appends a content hash and restarts `deployment/searxng` automatically whenever an overlay changes `settings.yml`.
- Extract `ServiceMonitor` and `searxng-monitoring-ingress` into `k8s/components/searxng-monitoring/` so environments without Prometheus Operator CRDs or monitoring namespaces can reuse `k8s/bases/searxng/` cleanly.
- Document `k8s/bases/crawl4ai/` extension points (`resources` limits, `replicas`, `networkpolicy-clients`) directly in its README rather than adding premature components.

## Rejected alternatives
- Injecting `useragent_suffix` through an init container environment variable: avoided unnecessary runtime scripting when Kustomize `configMapGenerator` (`behavior: merge`) handles build-time overrides natively and matches `k8s/bases/valkey/`.
