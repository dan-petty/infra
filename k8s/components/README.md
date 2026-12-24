# Kustomize components

Each folder `k8s/components/<component>/` is one Kustomize component (`kind: Component`): a part
that a consumer adds to its own overlay with `components:`. A component holds no value of one
environment. The Prometheus rules of a component are in `rules/*.rules.yaml`, and the job
`k8s-validate` of CI checks them with `promtool check rules`.

Kustomize cannot build a component alone. So each component has a test overlay in
`k8s/tests/<component>/` that adds it to a base, with `example.com` and RFC 5737 values.

The README of each component names its consumers.

| Component | Content | Consumers |
| --- | --- | --- |
| `example` | A ConfigMap of one Prometheus rule file: the fixture of the checks. | None. |
| `valkey-persistence` | The claim `valkey-data` for `/data` of the base `valkey` ([README](../bases/valkey/README.md)). | None yet. Planned: a service queue store. |
| `valkey-exporter` | The `redis_exporter` sidecar on port 9121 of the base `valkey`, and its NetworkPolicy. | None yet. Planned: dan-petty/homelab#88 and the stores of devops-cli. |
| `valkey-acl` | The ACL users of the base `valkey` from the Secret `valkey-acl`. | None yet. Planned: the stores of devops-cli. |
| `default-perimeter` | The NetworkPolicies `default-perimeter-ingress` (deny, with the monitoring scrape) and `default-perimeter-egress` (deny, with DNS). | Platform services. |
| `gvisor-runtimeclass` | The RuntimeClass `gvisor` with handler `runsc`, its memory overhead and the node label of the gvisor role. | Clusters with the gvisor role and dan-petty/homelab#87. |
| `argocd-networkpolicy` | Generic NetworkPolicies for the argocd namespace: intra-namespace, Traefik ingress, metrics scrape and API/Git egress. | dan-petty/homelab#94. |
| `monitoring-scrape` | Single-type Ingress NetworkPolicy admitting namespace `monitoring` to pods labelled `monitoring.devops-cli/scrape: "true"` on named TCP port `metrics`. | Planned: service repositories and platform workloads. |
| `tenant-public-route-hosts` | The admission policy that limits the hosts of the public routes of a service tenant, and its `Deny` binding ([README](tenant-public-route-hosts/README.md)). | None yet. Planned: each cluster with a service tenant that has public routes. |
| `searxng-monitoring` | ServiceMonitor `searxng` on port `http` (`/metrics` with `searxng-metrics-auth`) and NetworkPolicy `searxng-monitoring-ingress` admitting namespace `monitoring`. | dan-petty/homelab (`research`). |
| [`public-admission-policies`](public-admission-policies/README.md) | ValidatingAdmissionPolicies for public ingress: no external Services, guardrails for public routes, and image digests. | dan-petty/homelab#1225. |
| [`public-service`](public-service/README.md) | A ResourceQuota, a LimitRange and NetworkPolicies for the namespace of a public service. | None yet. Planned: public services. |

A consumer pins a component at a release tag of infra:

```yaml
components:
  - https://github.com/dan-petty/infra//k8s/components/<component>?ref=vX.Y.Z
```
