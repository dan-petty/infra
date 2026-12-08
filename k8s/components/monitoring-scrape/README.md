# monitoring-scrape

Adds a single-type `Ingress` `NetworkPolicy` (`monitoring-scrape-ingress`) that admits Prometheus
scrapes from namespace `monitoring` to any pod carrying label
`monitoring.devops-cli/scrape: "true"` on the named TCP port `metrics`.

## Usage

Add the component to a service Kustomization overlay, label the scrapeable pod template with
`monitoring.devops-cli/scrape: "true"`, name the metrics container port `metrics`, and set the
standard Prometheus pod annotations:

```yaml
podAnnotations:
  prometheus.io/scrape: "true"
  prometheus.io/port: "9090"
  prometheus.io/path: "/metrics"
```

## Consumers

- Planned: service repositories (such as `dan-petty/danielpetty.com`) and workloads in
  `dan-petty/homelab`.
