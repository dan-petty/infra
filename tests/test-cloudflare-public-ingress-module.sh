#!/usr/bin/env bash
# Offline test of tf/modules/cloudflare-public-ingress using mock_provider "cloudflare".
# Run from the repository root: tests/test-cloudflare-public-ingress-module.sh.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
module="$root/tf/modules/cloudflare-public-ingress"

tofu -chdir="$module" init -backend=false -input=false >/dev/null
tofu -chdir="$module" test
