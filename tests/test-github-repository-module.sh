#!/usr/bin/env bash
# Test of the module tf/modules/github-repository. Run it from the repository root:
# tests/test-github-repository-module.sh. It runs `tofu test` in the module. The test file uses
# mock_provider "github", so the run needs no GitHub token. `tofu init` downloads the provider from
# the registry.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
module="$root/tf/modules/github-repository"

tofu -chdir="$module" init -backend=false -input=false >/dev/null
tofu -chdir="$module" test
