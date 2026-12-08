#!/usr/bin/env bash
# Checks invariants of Kustomize bases and components in dan-petty/infra.
# Run from the repository root: tests/test-k8s-bases.sh.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
failures=0
cases=0

# Every Deployment whose kustomization.yaml sets images: keeps its image field untagged and
# unpinned so Renovate updates only the single images: pin in kustomization.yaml (#421).
cases=$((cases + 1))
pinned_deployments=""
for kust in "$root"/k8s/bases/*/kustomization.yaml "$root"/k8s/components/*/kustomization.yaml; do
  dir="$(dirname "$kust")"
  deploy="$dir/deployment.yaml"
  [[ -f "$deploy" ]] || continue
  if yq -e '(.images // []) | length > 0' "$kust" >/dev/null 2>&1; then
    while IFS= read -r image; do
      [[ -n "$image" ]] || continue
      name_tail="${image##*/}"
      if [[ "$image" == *@* || "$name_tail" == *:* ]]; then
        pinned_deployments="$pinned_deployments ${deploy#"$root"/}"
        break
      fi
    done < <(yq -r '((.spec.template.spec.initContainers // [])[], (.spec.template.spec.containers // [])[]) | .image // ""' "$deploy")
  fi
done
if [[ -z "$pinned_deployments" ]]; then
  echo "ok   k8s/: each Deployment whose kustomization.yaml sets images: keeps image untagged and unpinned"
else
  echo "FAIL k8s/: a Deployment whose kustomization.yaml sets images: carries a tag or digest in:$pinned_deployments"
  failures=$((failures + 1))
fi

# Every helm/*/test-chart/Chart.yaml floats on "*" with no committed Chart.lock so Renovate does
# not duplicate consumer Helm chart updates (#477).
cases=$((cases + 1))
bad_charts=""
for chart in "$root"/helm/*/test-chart/Chart.yaml; do
  dir="$(dirname "$chart")"
  ver="$(yq -r '.dependencies[0].version // ""' "$chart")"
  if [[ "$ver" != "*" || -f "$dir/Chart.lock" ]]; then
    bad_charts="$bad_charts ${dir#"$root"/}"
  fi
done
if [[ -z "$bad_charts" ]]; then
  echo "ok   helm/: every test-chart floats with version \"*\" and has no committed Chart.lock"
else
  echo "FAIL helm/: pinned test-chart or committed Chart.lock found in:$bad_charts"
  failures=$((failures + 1))
fi

echo "$((cases - failures)) of $cases cases passed"
[ "$failures" -eq 0 ]
