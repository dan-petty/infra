#!/usr/bin/env bash
# The static checks of the chart charts/signed-images: helm lint and helm template with the values of
# ci/, and its unit tests.
#
# The chart is not in the input helm-charts of ci.yml: the kubeconform schema of ClusterImagePolicy in
# the devtools image (datreeio/CRDs-catalog) is older than the field signatureFormat, so the strict check
# refuses it. The API server of tests/test-signed-images.sh checks each field against the CRD of the
# checker. Move the chart to helm-charts when the catalog has the field.
#
# It runs helm and untt (helm-unittest) of the devtools image.
set -euo pipefail

chart="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/charts/signed-images"

for values in "$chart"/ci/*-values.yaml; do
  helm lint --strict "$chart" --values "$values"
  helm template signed-images "$chart" --values "$values" >/dev/null
done
untt "$chart"
