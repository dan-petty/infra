#!/usr/bin/env bash
# The chart charts/signed-images and the values template helm/policy-controller, on a throwaway
# cluster of this machine.
#
#   tests/test-signed-images.sh          start a cluster, run the cases and delete the cluster
#   KEEP=1 tests/test-signed-images.sh   keep the cluster for a look
#
# The images and their proof are real: the checker reads them from ghcr.io. Each image that must be
# refused is also tried in a namespace that the checker does not cover, where the cluster must admit
# it. So a refusal comes from the checker and not from a mistake in the pod.
#
# It runs docker, helm and jq. No image of a case runs: the cluster only answers whether it may.
#
# shellcheck disable=SC2016 # The jq filters name variables of jq, not of the shell.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
node=signed-images-node
k3s_image="docker.io/rancher/k3s:v1.37.4-k3s1"
checker_chart="${CHECKER_CHART:-oci://ghcr.io/sigstore/helm-charts/policy-controller}"
failures=0
cases=0

# The release v0.461.21 of devops-cli, by its digest and by its tag.
release="ghcr.io/dan-petty/devops-cli/mcp-server@sha256:dbbaf92238c60fafcc6521c8e846bda36c315afdff35b5d7d616829490be434b"
release_tag="ghcr.io/dan-petty/devops-cli/mcp-server:v0.461.21"
# One platform of that release, by its own digest. The proof is for the whole release, so this digest
# has none.
no_proof="ghcr.io/dan-petty/devops-cli/mcp-server@sha256:97d36ac522b4a7d312ea01ac9a4af17ad2b9db070c95923ce0e112709fcfeefd"
# An image with real proof from another workflow of the same owner.
another_workflow="ghcr.io/dan-petty/devtools@sha256:746372afd1bba36317a13c7091c5274760f7aa09f173eec8815458ac39f17a66"
# An image with real proof from someone else: the runner of GitHub.
someone_else="ghcr.io/actions/actions-runner@sha256:c42d2486c3e48af611257202bf1616cceaa916d5b56d5a1c84a5a138d206e84f"
# An image that no rule names: the checker itself.
no_rule="ghcr.io/sigstore/policy-controller/policy-controller@sha256:0492bb264fb1d9bdc8e3f343ef542cc85b7dd7c7fd8d9524b453c2bd31a1d128"

down() { docker rm --force --volumes "$node" >/dev/null 2>&1 || true; }
finish() { [ -n "${KEEP-}" ] || down; }
trap finish EXIT

k() { docker exec --interactive "$node" kubectl "$@"; }

check() { # check NAME COMMAND...: the case passes when the command succeeds.
  local name="$1"
  shift
  cases=$((cases + 1))
  if "$@" >/dev/null 2>&1; then
    echo "ok   $name"
  else
    failures=$((failures + 1))
    echo "FAIL $name"
  fi
}

until_ok() { # until_ok SECONDS COMMAND...: run the command until it succeeds.
  local end=$((SECONDS + $1))
  shift
  until "$@" >/dev/null 2>&1; do
    if [ "$SECONDS" -ge "$end" ]; then
      echo "This did not work in time: $*" >&2
      "$@" >&2 || true
      return 1
    fi
    sleep 2
  done
}

# pod IMAGE [FILTER]: a pod with the image, after the jq filter. The scheduling gate keeps it from
# starting.
pod() {
  jq --null-input --arg image "$1" '{
    apiVersion: "v1", kind: "Pod", metadata: {name: "probe"},
    spec: {
      schedulingGates: [{name: "example.com/test"}],
      containers: [{name: "app", image: $image}]
    }
  }' | jq --arg release "$release" --arg bad "$no_proof" "${2-.}"
}
# admitted NAMESPACE IMAGE [FILTER]: the cluster admits the pod.
admitted() { pod "${@:2}" | k --namespace "$1" create --dry-run=server --output json --filename -; }
deployed() { # deployed NAMESPACE IMAGE: the cluster admits a Deployment with the image.
  k --namespace "$1" create deployment app --image "$2" --dry-run=server
}
# denied TEXT COMMAND [ARGUMENT]...: COMMAND works in the namespace uncovered, fails in the namespace
# covered, and its answer there names the reason TEXT. It gets the namespace as its first argument.
denied() {
  local text="$1" command="$2" answer
  shift 2
  "$command" uncovered "$@" || return 1
  if answer="$("$command" covered "$@" 2>&1)"; then
    echo "The cluster admits it."
    return 1
  fi
  echo "$answer"
  grep --quiet --fixed-strings -- "$text" <<<"$answer"
}
# refused TEXT IMAGE [FILTER]: the cluster refuses the pod for the reason TEXT.
refused() { denied "$1" admitted "${@:2}"; }
rules() { # rules [ARGUMENT]...: apply the chart of the rules.
  helm template signed-images "$root/charts/signed-images" --values "$root/tests/signed-images/values.yaml" "$@" |
    k apply --filename - >/dev/null
  k wait --for=condition=Ready clusterimagepolicy --all --timeout=60s >/dev/null
}

echo "Start the cluster and the checker"
down
docker run --detach --name "$node" --hostname node --privileged --tmpfs /run --tmpfs /var/run \
  "$k3s_image" server --disable traefik,metrics-server,servicelb,local-storage >/dev/null
until_ok 120 k wait --for=condition=Ready node/node --timeout=5s
k create namespace policy-controller >/dev/null
k label namespace policy-controller pod-security.kubernetes.io/enforce=restricted >/dev/null
helm template policy-controller "$checker_chart" --namespace policy-controller --no-hooks \
  --values "$root/helm/policy-controller/values.yaml" | k apply --namespace policy-controller --filename - >/dev/null
k --namespace policy-controller rollout status deployment/policy-controller-webhook --timeout=180s >/dev/null
k create namespace uncovered >/dev/null
k create namespace covered >/dev/null
k label namespace covered policy.sigstore.dev/include=true >/dev/null
until_ok 60 rules
# The checker takes each rule from a watch, and the API server takes its policies from another one.
until_ok 60 refused "release-image.yml@refs/heads/main" "$another_workflow"
until_ok 60 refused "image volume" "$release" '.spec.volumes = [{name: "data", image: {reference: $bad}}]'

echo
echo "What must run"
check "the release of devops-cli" admitted covered "$release"
pinned() { admitted covered "$release_tag" | jq -e --arg digest "${release#*@}" '.spec.containers[0].image | endswith($digest)'; }
check "the release in a Deployment" deployed covered "$release"
check "the same release by its tag, which the checker replaces with the digest it checked" pinned

echo
echo "What must not run"
check "an image with no proof" refused "no valid bundles exist" "$no_proof"
check "an image from someone else, with real proof" refused \
  'got "https://github.com/actions/' "$someone_else"
check "an image from another workflow of the same owner, with real proof" refused \
  'got "https://github.com/dan-petty/devtools/' "$another_workflow"
check "an image that no rule names" refused "no matching policies" "$no_rule"

echo
echo "An image with no proof, next to the real release"
check "in a second container" refused "no valid bundles exist" "$release" \
  '.spec.containers += [{name: "helper", image: $bad}]'
check "in an init container" refused "no valid bundles exist" "$release" \
  '.spec.initContainers = [{name: "helper", image: $bad}]'
check "in a sidecar" refused "no valid bundles exist" "$release" \
  '.spec.initContainers = [{name: "helper", image: $bad, restartPolicy: "Always"}]'
check "in an image volume" refused "image volume" "$release" \
  '.spec.volumes = [{name: "data", image: {reference: $bad}}]'
for namespace in covered uncovered; do
  pod "$release" '.metadata.name = "existing"' | k --namespace "$namespace" create --filename - >/dev/null
done
debug() { # debug NAMESPACE IMAGE: add a debug container to the pod.
  k --namespace "$1" patch pod existing --subresource ephemeralcontainers --dry-run=server \
    --patch "{\"spec\": {\"ephemeralContainers\": [{\"name\": \"debug\", \"image\": \"$2\"}]}}"
}
check "in a debug container of a pod that exists" denied "no valid bundles exist" debug "$no_proof"
swapped() { # swapped NAMESPACE IMAGE: change the image of the pod.
  k --namespace "$1" set image pod/existing "app=$2" --dry-run=server
}
check "in place of the image of a pod that exists" denied "no valid bundles exist" swapped "$no_proof"
check "in a Deployment" denied "no valid bundles exist" deployed "$no_proof"

echo
echo "A rule for an image that its workflow builds from release tags"
tag_rule() { rules --set "images[1].repository=dan-petty/devtools,images[1].workflow=image.yml,images[1].ref=$1"; }
tag_rule 'refs/tags/v*'
check "an image from a tag that the rule names" until_ok 60 admitted covered "$another_workflow"
tag_rule 'refs/tags/v2*'
check "not an image from another tag" until_ok 60 refused 'got "https://github.com/dan-petty/devtools/' "$another_workflow"

echo
echo "Warnings only, for the first weeks"
rules --set mode=warn
warned() { # warned TEXT IMAGE [FILTER]: the cluster admits the pod and shows a warning.
  local answer
  answer="$(admitted covered "${@:2}" 2>&1)" || return 1
  grep --quiet "^Warning:.*$1" <<<"$answer"
}
until_ok 60 warned "no valid bundles exist" "$no_proof"
check "an image with no proof runs with a warning" warned "no valid bundles exist" "$no_proof"
check "an image volume runs with a warning" warned "image volume" "$release" \
  '.spec.volumes = [{name: "data", image: {reference: $bad}}]'
rules
until_ok 60 refused "no valid bundles exist" "$no_proof"

echo
echo "The checker is down"
k --namespace policy-controller scale deployment/policy-controller-webhook --replicas 0 >/dev/null
k --namespace policy-controller wait --for=delete pod --selector app.kubernetes.io/name=policy-controller \
  --timeout=90s >/dev/null
check "not even the release starts" refused "failed calling webhook" "$release"
k --namespace policy-controller scale deployment/policy-controller-webhook --replicas 2 >/dev/null
k --namespace policy-controller rollout status deployment/policy-controller-webhook --timeout=180s >/dev/null
check "the release starts again when the checker is back" until_ok 60 admitted covered "$release"

echo
echo "$cases cases, $failures failures"
[ "$failures" -eq 0 ]
