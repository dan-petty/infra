#!/usr/bin/env bash
# Checks invariants of the agentgateway bases (devops-cli ADR 0078).
# Run from the repository root: tests/test-agentgateway-bases.sh.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
failures=0
cases=0

check() {
  cases=$((cases + 1))
  if yq -e "$2" <<<"$3" >/dev/null 2>&1; then
    echo "ok   $1"
  else
    echo "FAIL $1"
    failures=$((failures + 1))
  fi
}

for plane in public private; do
  out="$(kustomize build "$root/k8s/tests/agentgateway-$plane")"
  check "$plane: the Gateway uses the class agentgateway and its parameters" \
    "select(.kind == \"Gateway\") | .spec.gatewayClassName == \"agentgateway\" and .spec.infrastructure.parametersRef.name == \"$plane\"" "$out"
  check "$plane: the Gateway names the namespaces that attach routes" \
    'select(.kind == "Gateway") | [.spec.listeners[].allowedRoutes.namespaces.from] | all_c(. == "Selector")' "$out"
  check "$plane: the proxy Service is ClusterIP" \
    'select(.kind == "AgentgatewayParameters") | .spec.service.spec.type == "ClusterIP"' "$out"
  check "$plane: the proxy image has a digest" \
    'select(.kind == "AgentgatewayParameters") | .spec.image.digest | test("^sha256:[0-9a-f]{64}$")' "$out"
  check "$plane: the proxy pod has the seccomp profile of Pod Security restricted" \
    'select(.kind == "AgentgatewayParameters") | .spec.deployment.spec.template.spec.securityContext.seccompProfile.type == "RuntimeDefault"' "$out"
  check "$plane: access logs drop the client address and the path" \
    'select(.kind == "AgentgatewayPolicy") | .spec.frontend.accessLog.attributes.remove | contains(["src.addr", "http.path"])' "$out"
  check "$plane: network policies select the proxy by the Gateway API label" \
    "select(.kind == \"NetworkPolicy\" and .metadata.name == \"agentgateway-$plane-ingress\") | .spec.podSelector.matchLabels.\"gateway.networking.k8s.io/gateway-name\" == \"$plane\"" "$out"
done

out="$(kustomize build "$root/k8s/tests/agentgateway-public")"
check "public: the Gateway limits the rate of each client" \
  'select(.kind == "AgentgatewayPolicy") | .spec.traffic.rateLimit.local[0].key | test("cf-connecting-ip")' "$out"

check "public: the Gateway ends a slow request" \
  'select(.kind == "AgentgatewayPolicy") | .spec.traffic.timeouts.request == "30s"' "$out"
check "public: the Gateway limits the body of a request and the requests of the proxy" \
  'select(.kind == "AgentgatewayPolicy") | .spec.traffic.buffer.request.maxBytes == "4Mi" and .spec.frontend.http.maxConcurrentRequests > 0' "$out"
out_otel="$(kustomize build "$root/k8s/tests/otel-ingest")"
check "otel-ingest: the ingress policy admits the pods of the public Gateway" \
  'select(.kind == "NetworkPolicy" and .metadata.name == "otel-ingest-ingress") | [.spec.ingress[0].from[].podSelector.matchLabels."gateway.networking.k8s.io/gateway-name"] | contains(["public"])' "$out_otel"

out="$(kustomize build "$root/k8s/tests/agentgateway-private")"
check "private: the Gateway sets no response header on each route" \
  'select(.kind == "AgentgatewayPolicy") | .spec.traffic.headerModifiers == null' "$out"

out="$(kustomize build "$root/k8s/tests/public-admission-policies")"
check "a public HTTPRoute must name explicit hosts" \
  'select(.metadata.name == "require-public-route-guardrails") | .spec.validations[0].expression | test("hostnames")' "$out"

echo "$((cases - failures)) of $cases cases passed"
[ "$failures" -eq 0 ]
