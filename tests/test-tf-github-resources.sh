#!/usr/bin/env bash
# The guard of ADR 0041: no direct github_* secret or webhook resource under tf/. An agent
# sets a secret with devops repos onboard, and OpenTofu never holds the value in its state. Run it from the repository
# root: tests/test-tf-github-resources.sh.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

pattern='resource "github_(actions_(environment_)?secret|actions_organization_secret|dependabot_secret|codespaces_secret|repository_webhook)"'
if git grep -nE "$pattern" -- tf/; then
  echo "A resource under tf/ holds a secret or a webhook (ADR 0041)." >&2
  exit 1
fi
echo "No direct secret or webhook resource under tf/."
