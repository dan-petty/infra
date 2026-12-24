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
out_public="$out"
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

# The chart grants no events in its own namespace when rbac.gatewayNamespaces is set, so the
# controller cannot record the Events of its leader election (#589).
out="$(kustomize build "$root/k8s/tests/agentgateway-controller")"
check "controller: the Role grants only the create and patch of core events" \
  'select(.kind == "Role") | .metadata.namespace == "agentgateway-system" and (.rules | length) == 1 and (.rules[0].apiGroups | join(",")) == "" and (.rules[0].resources | join(",")) == "events" and (.rules[0].verbs | join(",")) == "create,patch"' "$out"
check "controller: the RoleBinding gives the Role to the ServiceAccount of the controller" \
  'select(.kind == "RoleBinding") | .metadata.namespace == "agentgateway-system" and .roleRef.name == "agentgateway-controller-events" and .subjects[0].kind == "ServiceAccount" and .subjects[0].name == "agentgateway" and .subjects[0].namespace == "agentgateway-system"' "$out"

out="$(kustomize build "$root/k8s/tests/public-admission-policies")"
check "a public HTTPRoute must name explicit hosts" \
  'select(.metadata.name == "require-public-route-guardrails") | .spec.validations[0].expression | test("hostnames")' "$out"

# The chart service-tenant, the Gateway public and the policy of the component
# tenant-public-route-hosts share one label and one annotation, and only this test reads all three.
tenant="$(helm template tenant "$root/charts/service-tenant" --values "$root/charts/service-tenant/ci/test-values.yaml" \
  --set-json 'namespaces=[{"name": "example", "publicRoutes": {"hostnames": ["api.example.com"]}}]' |
  yq 'select(.kind == "Namespace")')"
hosts="$(kustomize build "$root/k8s/tests/tenant-public-route-hosts")"
binding="$(yq 'select(.kind == "ValidatingAdmissionPolicyBinding")' <<<"$hosts")"
# shellcheck disable=SC2016 # $l is a variable of yq.
selected='.metadata.labels as $l | env(SELECTOR) | to_entries | all_c($l[.key] == .value)'
SELECTOR="$(yq -o=json -I0 'select(.kind == "Gateway") | .spec.listeners[0].allowedRoutes.namespaces.selector.matchLabels' <<<"$out_public")" \
  check "tenant hosts: the Gateway admits a tenant namespace with publicRoutes" \
  "$selected" "$tenant"
SELECTOR="$(yq -o=json -I0 '.spec.matchResources.namespaceSelector.matchLabels' <<<"$binding")" \
  check "tenant hosts: the binding selects each tenant namespace" \
  "$selected" "$tenant"
check "tenant hosts: the binding denies" \
  '.spec.validationActions | contains(["Deny"])' "$binding"
POLICY="$(yq '.spec.policyName' <<<"$binding")" check "tenant hosts: the bound policy reads the annotation that the chart writes" \
  'select(.kind == "ValidatingAdmissionPolicy" and .metadata.name == strenv(POLICY)) | .spec.variables[0].expression | contains("annotations[\"public-ingress-hostnames\"]")' "$hosts"
check "tenant hosts: the chart writes the hosts into that annotation" \
  '.metadata.annotations["public-ingress-hostnames"] == "api.example.com"' "$tenant"

# The public Traefik is gone: no public base, policy or test names it (#600).
out_cf="$(kustomize build "$root/k8s/tests/cloudflared-public")"
check "public: the tunnel may reach the pods of the Gateway on TCP 8080" \
  'select(.kind == "NetworkPolicy" and .metadata.name == "cloudflared-public-to-agentgateway") | .spec.egress[0].to[0].podSelector.matchLabels."gateway.networking.k8s.io/gateway-name" == "public" and .spec.egress[0].ports[0].port == 8080' "$(kustomize build "$root/k8s/tests/agentgateway-public")"
out_svc="$(kustomize build "$root/k8s/tests/public-service")"
check "public-service: ingress admits the pods of the public Gateway" \
  'select(.kind == "NetworkPolicy" and .metadata.name == "public-service-ingress") | [.spec.ingress[0].from[].podSelector.matchLabels."gateway.networking.k8s.io/gateway-name"] | contains(["public"])' "$out_svc"
for built in "$out_otel" "$out_cf" "$out_svc" "$(kustomize build "$root/k8s/tests/public-admission-policies")" "$(kustomize build "$root/k8s/tests/agentgateway-public")"; do
  cases=$((cases + 1))
  if grep -qi traefik <<<"$built"; then
    echo "FAIL a built public root names traefik"
    failures=$((failures + 1))
  else
    echo "ok   a built public root names no traefik"
  fi
done
for gone in k8s/bases/public-ingress-middlewares k8s/tests/public-ingress-middlewares helm/traefik/values-public.yaml tests/test-traefik-values.sh k8s/components/public-admission-policies/require-public-ingress-guardrails.yaml; do
  cases=$((cases + 1))
  if [ -e "$root/$gone" ]; then
    echo "FAIL $gone still exists"
    failures=$((failures + 1))
  else
    echo "ok   $gone is gone"
  fi
done

echo "$((cases - failures)) of $cases cases passed"
[ "$failures" -eq 0 ]
