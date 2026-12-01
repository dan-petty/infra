#!/usr/bin/env bash
# Tests of the base k8s/bases/browser with its test overlay k8s/tests/browser. Run it with
# `mise exec -- tests/test-browser-base.sh`. It runs kustomize and yq.
#
# The Playwright server refuses a client of another minor release, and it finds only the browsers of
# its own release in the image. The release is pinned two times: in the image tag and in the npm lock
# of the server. Renovate merges an update after the checks pass, so this check refuses a render in
# which the two pins differ.
#
# The yq expressions in single quotes hold $ for the variables of yq, not for the shell.
# shellcheck disable=SC2016
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
overlay="$root/k8s/tests/browser"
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

# images FILE: the image of each container and init container of the Deployment in the render FILE.
images() {
  yq 'select(.kind == "Deployment") | (.spec.template.spec.initContainers[], .spec.template.spec.containers[]) | .image' "$1"
}

# lock_file FILE NAME: the file NAME of the ConfigMap of the server lock in the render FILE.
lock_file() {
  NAME="$2" yq 'select(.kind == "ConfigMap" and (.metadata.name | test("^browser-server-lock"))) | .data[strenv(NAME)]' "$1"
}

# same_release FILE: succeeds when each image tag, the package file and the two packages of the lock
# of the render FILE name one release. It prints the releases that it read.
same_release() {
  local file="$1" releases
  releases="$({
    images "$file" | sed -E 's/@sha256:.*//; s/.*:v([0-9]+\.[0-9]+\.[0-9]+)-.*/image \1/'
    lock_file "$file" package.json | yq -p json '"package " + .dependencies.playwright'
    lock_file "$file" package-lock.json |
      yq -p json '(.packages["node_modules/playwright"].version, .packages["node_modules/playwright-core"].version) | "lock " + .'
  })"
  echo "$releases"
  [ "$(wc -l <<<"$releases")" -eq 5 ] &&
    ! grep -qvE '^(image|package|lock) [0-9]+\.[0-9]+\.[0-9]+$' <<<"$releases" &&
    [ "$(awk '{print $2}' <<<"$releases" | sort -u | wc -l)" -eq 1 ]
}

kustomize build "$overlay" >"$work/render.yaml"

if same_release "$work/render.yaml" >"$work/releases"; then
  pass "the image tag, the package file and the lock name one release"
else
  fail "the releases differ: $(tr '\n' ';' <"$work/releases")"
fi

# The check must fail for each pin that moves alone.
sed -E 's#(mcr\.microsoft\.com/playwright:v)[0-9]+\.[0-9]+\.[0-9]+#\19.9.9#' "$work/render.yaml" >"$work/image.yaml"
if same_release "$work/image.yaml" >/dev/null; then
  fail "an image tag of another release passes"
else
  pass "an image tag of another release fails"
fi

yq 'with(select(.kind == "ConfigMap" and (.metadata.name | test("^browser-server-lock")));
  .data["package-lock.json"] |= (from_json | .packages["node_modules/playwright-core"].version = "9.9.9" | to_json))' \
  "$work/render.yaml" >"$work/lock.yaml"
if same_release "$work/lock.yaml" >/dev/null; then
  fail "a lock of another release passes"
else
  pass "a lock of another release fails"
fi

echo "$cases cases, $failures failures"
[ "$failures" -eq 0 ]
