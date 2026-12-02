#!/usr/bin/env bash
# Test of the root tf/github/dan-petty. Run it from the repository root: tests/test-tf-github-root.sh.
# It runs `tofu test` in the root. The test file uses mock_provider "github", so the run needs no
# GitHub token and no state. `tofu init` downloads the provider from the registry and reads the lock
# file without a change.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/tf/github/dan-petty"

tofu -chdir="$root" init -backend=false -input=false -lockfile=readonly >/dev/null
tofu -chdir="$root" test
