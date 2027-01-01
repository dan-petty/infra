#!/usr/bin/env bash
# Start or stop the throwaway cluster of tests/test-agent-sandbox.sh: one k3s node in a container,
# with gVisor, on a Docker network of the documentation range 198.51.100.0/24. The cluster gets its
# names from the stand-in for the internet, so no test request leaves the machine.
#
#   tests/agent-sandbox/cluster.sh up
#   tests/agent-sandbox/cluster.sh down
#
# It runs docker, curl, openssl and sha512sum.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
state="${AGENT_SANDBOX_STATE:-${TMPDIR:-/tmp}/agent-sandbox}"
k3s_image="docker.io/rancher/k3s:v1.37.4-k3s1"
python_image="$(sed -n 's/^ *image: \(.*python.*\)$/\1/p' "$here/../../k8s/tests/agent-sandbox/agent-job.yaml")"
# The pin of the role gvisor (ansible/roles/gvisor/defaults/main.yml).
gvisor_version="$(sed -n 's/^gvisor_version: "\(.*\)"$/\1/p' "$here/../../ansible/roles/gvisor/defaults/main.yml")"

down() {
  docker rm --force --volumes agent-sandbox-node agent-sandbox-sites agent-sandbox-metadata >/dev/null 2>&1 || true
  docker network rm agent-sandbox >/dev/null 2>&1 || true
}

# The binaries of the pinned gVisor release, with a check of their digest.
gvisor() {
  local url
  url="https://storage.googleapis.com/gvisor/releases/release/$gvisor_version/$(uname -m)/gvisor.tar.bz2"
  mkdir -p "$state/gvisor"
  [ -x "$state/gvisor/runsc" ] && return
  curl -fsSL --retry 3 -o "$state/gvisor.tar.bz2" "$url"
  echo "$(curl -fsSL --retry 3 "$url.sha512" | cut -d' ' -f1)  $state/gvisor.tar.bz2" | sha512sum --check --quiet
  tar -xjf "$state/gvisor.tar.bz2" -C "$state/gvisor"
}

settings() {
  cat >"$state/config-v3.toml.tmpl" <<'EOF'
{{ template "base" . }}
{{- if not (index .ExtraRuntimes "runsc").RuntimeType }}
[plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.runsc]
  runtime_type = "io.containerd.runsc.v1"
[plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.runsc.options]
  TypeUrl = "io.containerd.runsc.v1.options"
  ConfigPath = "/etc/rancher/k3s/runsc.toml"
{{- end }}
EOF
  printf '[runsc_config]\n  platform = "systrap"\n' >"$state/runsc.toml"
  echo "nameserver 198.51.100.53" >"$state/resolv.conf"
  mkdir -p "$state/tls"
  openssl req -x509 -newkey rsa:2048 -nodes -days 1 -subj "/CN=example.com" \
    -keyout "$state/tls/tls.key" -out "$state/tls/tls.crt" 2>/dev/null
}

up() {
  down
  mkdir -p "$state"
  gvisor
  settings
  docker network create --subnet 198.51.100.0/24 agent-sandbox >/dev/null
  docker run --detach --name agent-sandbox-sites --network agent-sandbox --ip 198.51.100.53 \
    --cap-add NET_ADMIN --volume "$here/outside.py:/outside.py:ro" --volume "$state/tls:/tls:ro" \
    "$python_image" sh -c 'ip address add 198.51.100.10/24 dev eth0 &&
      ip address add 198.51.100.11/24 dev eth0 && exec python3 /outside.py sites' >/dev/null
  docker run --detach --name agent-sandbox-node --hostname node --privileged --network agent-sandbox \
    --tmpfs /run --tmpfs /var/run \
    --env PATH=/opt/gvisor:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/bin/aux \
    --volume "$state/gvisor:/opt/gvisor:ro" \
    --volume "$state/config-v3.toml.tmpl:/var/lib/rancher/k3s/agent/etc/containerd/config-v3.toml.tmpl:ro" \
    --volume "$state/runsc.toml:/etc/rancher/k3s/runsc.toml:ro" \
    --volume "$state/resolv.conf:/etc/sites-resolv.conf:ro" \
    "$k3s_image" server --disable traefik,metrics-server,servicelb,local-storage \
    --resolv-conf /etc/sites-resolv.conf >/dev/null
  docker run --detach --name agent-sandbox-metadata --network container:agent-sandbox-node \
    --cap-add NET_ADMIN --volume "$here/outside.py:/outside.py:ro" "$python_image" \
    sh -c 'ip address add 169.254.169.254/32 dev lo && exec python3 /outside.py metadata' >/dev/null
  local try
  for try in $(seq 60); do
    if docker exec agent-sandbox-node kubectl wait --for=condition=Ready node/node --timeout=5s >/dev/null 2>&1 &&
      docker exec agent-sandbox-node kubectl --namespace kube-system get service kube-dns >/dev/null 2>&1; then
      # The NodeRestriction plugin stops a node from setting this label on itself.
      docker exec agent-sandbox-node kubectl label node node node-restriction.kubernetes.io/gvisor=true >/dev/null
      return
    fi
    sleep 2
  done
  echo "The node is not ready after $try tries." >&2
  docker logs --tail 50 agent-sandbox-node >&2
  return 1
}

case "${1-}" in
  up) up ;;
  down) down ;;
  *)
    echo "Usage: $0 up|down" >&2
    exit 2
    ;;
esac
