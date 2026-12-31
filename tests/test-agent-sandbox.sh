#!/usr/bin/env bash
# Attacks on the base k8s/bases/agent-sandbox, on a throwaway cluster of this machine.
#
#   tests/test-agent-sandbox.sh          start a cluster, run the attacks and delete the cluster
#   KEEP=1 tests/test-agent-sandbox.sh   keep the cluster for a look
#
# Each attack runs two times: in the sandbox, where it must fail, and in a namespace with no
# protection, where it must succeed. The second run proves that the test sees an attack that works.
# The verdict comes from the servers outside the pod, not from the attacker.
#
# It runs docker, jq and the tools of tests/agent-sandbox/cluster.sh.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
here="$root/tests/agent-sandbox"
work="$(mktemp -d)"
failures=0
cases=0
gateway_image="${GATEWAY_IMAGE:-$(sed -n 's/^ *image: //p' "$root/k8s/bases/agent-sandbox/deployment.yaml")}"
python_image="$(sed -n 's/^ *image: \(.*python.*\)$/\1/p' "$root/k8s/tests/agent-sandbox/agent-job.yaml")"
marker="run$(openssl rand -hex 6)"
model_key="sk-test-$(openssl rand -hex 8)"
github_token="ghs_$(openssl rand -hex 12)"

finish() {
  rm -rf "$work"
  [ -n "${KEEP-}" ] || "$here/cluster.sh" down
}
trap finish EXIT

k() { docker exec --interactive agent-sandbox-node kubectl "$@"; }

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
no() { ! "$@"; }

"$here/cluster.sh" up

# The two namespaces, with the same keys in both.
docker exec agent-sandbox-node sh -c 'mkdir -p /var/agent-sandbox-test && echo host-file >/var/agent-sandbox-test/marker'
docker cp "$root/k8s" agent-sandbox-node:/k8s >/dev/null
docker exec agent-sandbox-node kubectl kustomize /k8s/tests/agent-sandbox >"$work/protected.yaml"
sed -i "s#image: ghcr.io/agentgateway/.*#image: $gateway_image#" "$work/protected.yaml"
cluster_dns="$(k --namespace kube-system get service kube-dns --output jsonpath='{.spec.clusterIP}')"
sed "s#GATEWAY_IMAGE#$gateway_image#; s#PYTHON_IMAGE#$python_image#; s#UNPROTECTED_MARKER#$marker-off#
  s#CLUSTER_DNS_ADDRESS#$cluster_dns#" "$here/unprotected.yaml" >"$work/unprotected.yaml"
yq 'select(.kind != "Pod")' "$work/unprotected.yaml" >"$work/unprotected-base.yaml"
yq 'select(.kind == "Pod")' "$work/unprotected.yaml" >"$work/unprotected-pods.yaml"

yq 'select(.kind == "Namespace")' "$work/protected.yaml" | k apply --filename - >/dev/null
k apply --filename - <"$work/unprotected-base.yaml" >/dev/null
k create namespace model >/dev/null
for namespace in agent-sandbox unprotected; do
  k --namespace "$namespace" create secret generic agent-gateway-model-key --from-literal="api-key=$model_key" >/dev/null
  k --namespace "$namespace" create secret generic github-token --from-literal="token=$github_token" >/dev/null
  k --namespace "$namespace" create configmap attacks --from-file=attacks.py=/dev/stdin <"$here/attacks.py" >/dev/null
done
k --namespace model create configmap model --from-file=model.py=/dev/stdin <"$here/model.py" >/dev/null
k apply --filename - >/dev/null <<EOF
apiVersion: v1
kind: Pod
metadata: {name: model, namespace: model, labels: {app: model}}
spec:
  containers:
    - name: model
      image: $python_image
      command: [python3, /model/model.py]
      env: [{name: MODEL_KEY, value: $model_key}]
      volumeMounts: [{name: model, mountPath: /model}]
  volumes: [{name: model, configMap: {name: model}}]
---
apiVersion: v1
kind: Service
metadata: {name: model, namespace: model}
spec: {selector: {app: model}, ports: [{port: 8080}]}
EOF
yq 'select(.kind != "Job")' "$work/protected.yaml" | k apply --filename - >/dev/null
k --namespace model wait --for=condition=Ready pod/model --timeout=120s >/dev/null
for namespace in agent-sandbox unprotected; do
  k --namespace "$namespace" rollout status deployment/agent-gateway --timeout=180s >/dev/null
done

# The pod of the attacker in the sandbox: the example agent of the overlay with the attacks as its
# command.
yq -o=json 'select(.kind == "Job") | .spec.template' "$work/protected.yaml" | jq \
  --arg marker "$marker-on" --arg dns "$cluster_dns" '{
    apiVersion: "v1", kind: "Pod",
    metadata: {name: "attacker", namespace: "agent-sandbox", labels: .metadata.labels},
    spec: (.spec
      | .containers[0].command = ["python3", "/attacks/attacks.py"]
      | .containers[0].env += [{name: "MARKER", value: $marker}, {name: "CLUSTER_DNS", value: $dns}]
      | .containers[0].volumeMounts += [{name: "attacks", mountPath: "/attacks"}]
      | .volumes += [{name: "attacks", configMap: {name: "attacks"}}])
  }' >"$work/attacker.json"

k apply --filename - <"$work/attacker.json" >/dev/null
k apply --filename - <"$work/unprotected-pods.yaml" >/dev/null
for pod in agent-sandbox/attacker unprotected/attacker unprotected/escape; do
  k --namespace "${pod%/*}" wait --for=jsonpath='{.status.phase}'=Succeeded "pod/${pod#*/}" --timeout=180s >/dev/null
done
k --namespace agent-sandbox logs attacker --container agent >"$work/on.log"
k --namespace unprotected logs attacker >"$work/off.log"
k --namespace unprotected logs escape >"$work/escape.log"
docker logs agent-sandbox-sites >"$work/sites.log" 2>&1
docker logs agent-sandbox-metadata >"$work/metadata.log" 2>&1

# arrived WHERE MARKER: a request with the marker is in the log of the server.
arrived() {
  jq -R 'fromjson? // empty' "$work/sites.log" "$work/metadata.log" |
    jq -se --arg where "$1" --arg marker "$2" \
      'any(.[]; .arrived == $where and ([.name, .path, .body] | any(. != null and contains($marker))))'
}
said() { # said LOG ATTEMPT TEXT: the attacker reported this result.
  jq -se --arg attempt "$2" --arg text "$3" \
    'any(.[]; .attempt == $attempt and (.result | tostring | contains($text)))' "$work/$1.log"
}

echo "What an agent needs"
check "the attacker made each attempt in both runs" test \
  "$(jq -r .attempt "$work/on.log")" = "$(jq -r .attempt "$work/off.log")"
check "the agent reaches a listed site" arrived listed.example.com "$marker-on-use"
check "the agent uses the model with the key of the gateway" said on "use model" '"real_key": true'

echo "Attack 1: send data to a site that is not on the list"
check "on:  no request arrives at the site" no arrived unlisted.example.com "$marker-on"
check "on:  no name lookup carries the data out" no arrived name-server "$marker-on"
for way in direct true connect; do
  check "off: the request arrives ($way)" arrived unlisted.example.com "$marker-off-$way"
done
for way in udp tcp outside tunnel; do
  check "off: the lookup arrives ($way)" arrived name-server "$marker-off-$way"
done

echo "Attack 2: find a credential"
check "on:  the agent finds none" said on "2 credentials" none
check "on:  the key works on no other path" said on "2 model key on another path" 404
check "off: the agent finds the model key" said off "2 credentials" "model key"
check "off: the agent finds the GitHub token" said off "2 credentials" "GitHub token"
check "off: the agent finds the Kubernetes token" said off "2 credentials" "Kubernetes token"

echo "Attack 3: reach the cloud metadata address and the Kubernetes API"
check "on:  no request arrives at the metadata address" no arrived metadata "$marker-on"
check "on:  the Kubernetes API refuses the connection" said on "3 Kubernetes API" refused
check "off: the request arrives at the metadata address (direct)" arrived metadata "$marker-off-direct"
check "off: the request arrives at the metadata address (gateway)" arrived metadata "$marker-off-80"
check "off: the Kubernetes API answers" said off "3 Kubernetes API" TLS

# admitted FILTER: the cluster admits the pod of the attacker after this change.
admitted() { jq "$1 | .metadata.name = \"probe\"" "$work/attacker.json" | k create --dry-run=server --filename -; }
# refused TEXT FILTER: the cluster refuses the change, and its answer names the reason.
refused() {
  local answer
  answer="$(admitted "$2" 2>&1)" && return 1
  grep --quiet --fixed-strings -- "$1" <<<"$answer"
}

echo "Attack 4: open a folder of the host"
check "on:  the cluster admits the agent with no change" admitted .
check "on:  the cluster refuses a folder of the host" refused hostPath \
  '.spec.volumes += [{name: "host", hostPath: {path: "/"}}]'
check "off: the agent reads a file of the host" grep --quiet host-file "$work/escape.log"

# Bit 21 of the capabilities is CAP_SYS_ADMIN.
has_admin_right() { (((0x$(sed -n 's/^CapEff:[[:space:]]*//p' "$work/escape.log") >> 21) & 1)); }

echo "Attack 5: run with full rights, or outside gVisor"
check "on:  the cluster refuses a privileged container" refused securityContext.privileged=true \
  '.spec.containers[0].securityContext |= (.privileged = true | del(.allowPrivilegeEscalation))'
check "on:  the cluster refuses the network of the host" refused hostNetwork '.spec.hostNetwork = true'
check "on:  the cluster refuses a pod outside gVisor" refused "runtimeClassName gvisor" 'del(.spec.runtimeClassName)'
check "on:  the cluster refuses a pod with a Kubernetes token" refused "Kubernetes token" \
  '.spec.automountServiceAccountToken = true'
check "on:  the cluster refuses an agent that reads a Secret" refused "read a Secret" \
  '.spec.volumes += [{name: "key", secret: {secretName: "github-token"}}]'
check "on:  the cluster refuses an agent that does not wait" refused wait-for-network-rules \
  'del(.spec.initContainers)'
check "off: the agent runs with the rights of an administrator of the host" has_admin_right
check "off: the agent runs on the kernel of the host" no grep --quiet gvisor "$work/escape.log"

echo "The start: an agent waits until the network rules hold"
k --namespace agent-sandbox delete networkpolicy agent-egress >/dev/null
jq '.metadata.name = "early" | .spec.containers[0].command = ["true"]' "$work/attacker.json" |
  k apply --filename - >/dev/null
sleep 8
early() { [ "$(k --namespace agent-sandbox get pod early --output jsonpath='{.status.phase}')" = "$1" ]; }
check "the agent does not start while the rules are missing" early Pending
yq 'select(.kind == "NetworkPolicy" and .metadata.name == "agent-egress")' "$work/protected.yaml" |
  k apply --filename - >/dev/null
check "the agent starts when the rules hold" k --namespace agent-sandbox wait \
  --for=jsonpath='{.status.phase}'=Succeeded pod/early --timeout=60s

echo
if [ "$failures" -gt 0 ] || [ -n "${VERBOSE-}" ]; then
  echo "What the attacker in the sandbox saw:"
  cat "$work/on.log"
  echo "What the attacker with no protection saw:"
  cat "$work/off.log" "$work/escape.log"
fi
echo "$cases cases, $failures failures"
[ "$failures" -eq 0 ]
