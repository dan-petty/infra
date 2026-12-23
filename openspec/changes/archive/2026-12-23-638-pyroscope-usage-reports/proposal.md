# Proposal: #638

## Why
Pyroscope sends anonymous usage reports to `stats.grafana.org` by default (#638). The templates of Loki, Tempo and Grafana turn this off, and the Pyroscope template does not.

## What Changes
- `helm/pyroscope/values.yaml` sets `usage-stats.enabled: false` in `pyroscope.extraArgs`.
- A helm-unittest case checks the argument of the container.

## Capabilities
None. No specification describes the Pyroscope template.

## Impact
The StatefulSet of a consumer gets one argument, so its pod starts again one time. The change fits one pull request.

## Feasibility
- `pkg/usagestats/reporter.go` of Pyroscope 2.5.1 defines the flag `usage-stats.enabled` with the default `true`.
- The render of the chart gives the container the argument `-usage-stats.enabled=false`.

## Existing Tool Considered
Pyroscope has the setting. The change adds no code.
