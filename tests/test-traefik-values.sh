#!/usr/bin/env bash
# Tests of the public Traefik overlay helm/traefik/values-public.yaml. Run it with
# `tests/test-traefik-values.sh`. It runs helm and yq.
#
# The Argo CD Application traefik-public gives the upstream chart traefik the value files
# helm/traefik/values.yaml and then helm/traefik/values-public.yaml. The values schema of the chart
# refuses a key that the chart does not name, and then the Application cannot render (#506). The test
# chart of helm/traefik gets only values.yaml, so this check renders both files in the same order with
# the latest upstream chart, as the test chart floats on the latest release (helm/README.md).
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

# render OVERLAY: render the latest upstream chart traefik with the values template and then the
# value file OVERLAY, as the Application traefik-public does.
render() {
  helm template traefik-public traefik --repo https://traefik.github.io/charts \
    --values "$root/helm/traefik/values.yaml" --values "$1"
}

if render "$root/helm/traefik/values-public.yaml" >"$work/render.yaml" 2>"$work/render.log"; then
  pass "the public overlay renders with the chart values schema"
else
  fail "the public overlay renders with the chart values schema"
  cat "$work/render.log"
fi

# Only the overlay sets providers.kubernetesIngress.ingressClass. With values.yaml alone, the chart
# also names the IngressClass traefik-public after the release, but it gives no such argument.
yq ea 'select(.kind == "Deployment") | .spec.template.spec.containers[].args[]' "$work/render.yaml" \
  >"$work/args.txt"
if grep -qxF -- '--providers.kubernetesingress.ingressClass=traefik-public' "$work/args.txt"; then
  pass "the Ingress provider of the render reads the class traefik-public of the overlay"
else
  fail "the Ingress provider of the render reads the class traefik-public of the overlay"
fi

yq '.providers.kubernetesIngress.allowCrossNamespace = false' "$root/helm/traefik/values-public.yaml" \
  >"$work/with-ingress-key.yaml"
if render "$work/with-ingress-key.yaml" >/dev/null 2>"$work/with-ingress-key.log"; then
  fail "the chart refuses the Ingress allowCrossNamespace key"
elif grep -qF "additional properties 'allowCrossNamespace' not allowed" "$work/with-ingress-key.log"; then
  pass "the chart refuses the Ingress allowCrossNamespace key"
else
  fail "the chart refuses the Ingress allowCrossNamespace key"
  cat "$work/with-ingress-key.log"
fi

echo "$((cases - failures)) of $cases cases passed"
[ "$failures" -eq 0 ]
