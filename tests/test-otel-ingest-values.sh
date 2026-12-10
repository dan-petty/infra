#!/usr/bin/env bash
# Tests of the public OTLP ingest overlay helm/otel-collector/values-ingest.yaml. Run it with
# `tests/test-otel-ingest-values.sh`. It runs helm and yq.
#
# The Argo CD Application otel-ingest gives the upstream chart opentelemetry-collector the value
# files helm/otel-collector/values.yaml and then helm/otel-collector/values-ingest.yaml. The test
# chart gets only values.yaml, so this check renders both files in that order with the latest
# upstream chart and checks the rendered collector config (#516).
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
failures=0
cases=0

pass() {
  cases=$((cases + 1))
  echo "ok   $1"
}

fail() {
  cases=$((cases + 1))
  failures=$((failures + 1))
  echo "FAIL $1"
}

if helm template otel-ingest opentelemetry-collector \
  --repo https://open-telemetry.github.io/opentelemetry-helm-charts \
  --values "$root/helm/otel-collector/values.yaml" \
  --values "$root/helm/otel-collector/values-ingest.yaml" \
  >"$work/render.yaml" 2>"$work/render.log"; then
  pass "the otel-ingest overlay renders with the upstream chart"
else
  fail "the otel-ingest overlay renders with the upstream chart"
  cat "$work/render.log"
fi

yq ea 'select(.kind == "ConfigMap") | .data.relay' "$work/render.yaml" >"$work/relay.yaml"

batch_size="$(yq '.processors.batch.send_batch_size // 0' "$work/relay.yaml")"
batch_max="$(yq '.processors.batch.send_batch_max_size // 0' "$work/relay.yaml")"
if [ "$batch_size" -gt 0 ] && [ "$batch_max" -ge "$batch_size" ]; then
  pass "processors.batch sets send_batch_size ($batch_size) <= send_batch_max_size ($batch_max)"
else
  fail "processors.batch sets send_batch_size <= send_batch_max_size (got size=$batch_size max=$batch_max)"
fi

limit_pct="$(yq '.processors.memory_limiter.limit_percentage // ""' "$work/relay.yaml")"
spike_pct="$(yq '.processors.memory_limiter.spike_limit_percentage // ""' "$work/relay.yaml")"
if [ -z "$limit_pct" ] && [ -z "$spike_pct" ]; then
  pass "processors.memory_limiter clears chart percentage defaults when using MiB limits"
else
  fail "processors.memory_limiter clears chart percentage defaults (got limit_percentage=$limit_pct spike_limit_percentage=$spike_pct)"
fi

receivers="$(yq '.receivers | keys | join(",")' "$work/relay.yaml")"
if [ "$receivers" = "otlp" ]; then
  pass "receivers enables only otlp (disables jaeger, zipkin, prometheus)"
else
  fail "receivers enables only otlp (got $receivers)"
fi

if ! grep -qF '(attributes,' "$work/relay.yaml" \
  && grep -qF 'delete_key(resource.attributes, "host.name")' "$work/relay.yaml" \
  && grep -qF 'truncate_all(resource.attributes, 128)' "$work/relay.yaml" \
  && grep -qF 'truncate_all(log.attributes, 256)' "$work/relay.yaml"; then
  pass "processors.transform/sanitize uses explicit resource.attributes and log.attributes"
else
  fail "processors.transform/sanitize uses explicit resource.attributes and log.attributes"
fi

insecure="$(yq '.exporters."otlp_http/internal".tls.insecure // false' "$work/relay.yaml")"
if [ "$insecure" = "true" ]; then
  pass "exporters.otlp_http/internal sets tls.insecure=true for internal HTTP"
else
  fail "exporters.otlp_http/internal sets tls.insecure=true (got $insecure)"
fi

quota_cpu="$(yq '.spec.hard."limits.cpu" // 0' "$root/k8s/bases/otel-ingest/resourcequota.yaml")"
quota_mem="$(yq '.spec.hard."limits.memory" // ""' "$root/k8s/bases/otel-ingest/resourcequota.yaml")"
if [ "$quota_cpu" -ge 3 ] && [ "$quota_mem" != "2Gi" ] && [ -n "$quota_mem" ]; then
  pass "otel-ingest ResourceQuota leaves surge headroom for 2 replicas (limits.cpu=$quota_cpu limits.memory=$quota_mem)"
else
  fail "otel-ingest ResourceQuota leaves surge headroom for 2 replicas (got limits.cpu=$quota_cpu limits.memory=$quota_mem)"
fi

echo "$((cases - failures)) of $cases cases passed"
[ "$failures" -eq 0 ]
