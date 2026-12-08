# Helm values templates

Each folder `helm/<chart>/` holds the values template `values.yaml` of one upstream chart: the
settings that are true for each cluster, such as security contexts, probes and alert rules. A
values template holds no value of one environment. The consumer gives the template to the upstream
chart, for example as a value file of an Argo CD Application, and adds its own values.

Each values template has a test chart `helm/<chart>/test-chart/` whose one dependency in
`Chart.yaml` floats on the latest upstream release (`version: "*"`, with no committed `Chart.lock`).
Renovate is disabled on `helm/*/test-chart/**` so `infra` does not duplicate consumer chart updates
(#477). `k8s-validate.sh` resolves the latest upstream chart with `helm dependency update`,
verifies its index digest, and removes the temporary `Chart.lock`. Take the dependency from the OCI
repository of the chart when it has one: `helm dependency build` of Helm 4 refuses an HTTP
repository that `helm repo add` did not add. `helm lint --strict` needs a `values.yaml` and a
`templates/` folder in the test chart.

The job `k8s-validate` of CI lints, renders and checks the test chart with the reusable workflow
`k8s-validate.yml` of [dan-petty/github-workflows](https://github.com/dan-petty/github-workflows)
(README.md, "Checks"). Its script `scripts/k8s-validate.sh` knows a test chart by its folder name
`test-chart`. It puts the values
template `../values.yaml` under the name of the dependency with yq, as Helm gives values to a
dependency, and gives that file to `helm lint`, `helm template` and `helm unittest`. The release has
the name of the dependency, so the objects have the names of an install with that release name.
The unit tests of the template are in `test-chart/tests/`.

## Templates

| Template | Upstream chart | Content | Consumers |
| --- | --- | --- | --- |
| [`external-secrets`](external-secrets/values.yaml) | `external-secrets` from `oci://ghcr.io/external-secrets/charts` | External Secrets Operator with its CRDs and the `PushSecret` controller: the Pod Security level `restricted`, requests, limits and probes, the metrics port 8080, the webhook port 10250, and one NetworkPolicy of the type `Ingress` for each pod (devops-cli ADR 0033). | dan-petty/homelab#82. |
| [`gitea`](gitea/values.yaml) | `gitea` from `oci://docker.gitea.com/charts` | Gitea git service: SQLite database, non-root security context, persistent storage protection, requests and limits. | dan-petty/homelab#93. |
| [`cloudnative-pg`](cloudnative-pg/values.yaml) | `cloudnative-pg` from `https://cloudnative-pg.github.io/charts` | CloudNativePG operator: rolling update strategy, non-root security context, requests and limits. | dan-petty/homelab#93. |
| [`plugin-barman-cloud`](plugin-barman-cloud/values.yaml) | `plugin-barman-cloud` from `https://cloudnative-pg.github.io/charts` | Barman Cloud plugin: non-root security context, requests and limits. | dan-petty/homelab#93. |
| [`argo-workflows`](argo-workflows/values.yaml) | `argo-workflows` from `oci://ghcr.io/argoproj/argo-helm` | Argo Workflows controller: controller deployment, non-root security context, requests and limits. | dan-petty/homelab#93. |
| [`cert-manager`](cert-manager/values.yaml) | `cert-manager` from `https://charts.jetstack.io` | cert-manager certificate controller: CRDs, non-root security context, requests and limits. | dan-petty/homelab#89. |
| [`traefik`](traefik/values.yaml) | `traefik` from `https://traefik.github.io/charts` | Traefik ingress controller: ClusterIP service, non-root security context, requests and limits. | dan-petty/homelab#89. |
| [`loki`](loki/values.yaml) | `loki` from `https://grafana-community.github.io/helm-charts` | Loki log aggregation service in Monolithic mode: TSDB storage, non-root security context, rolling update strategy, requests and limits. | dan-petty/homelab#93. |
| [`otel-collector`](otel-collector/values.yaml) | `opentelemetry-collector` from `https://open-telemetry.github.io/opentelemetry-helm-charts` | OpenTelemetry Collector deployment: non-root security context, read-only root filesystem, health check port, requests and limits. | dan-petty/homelab#93. |
| [`tempo`](tempo/values.yaml) | `tempo` from `https://grafana-community.github.io/helm-charts` | Grafana Tempo single-binary mode: non-root security context, read-only root filesystem, requests and limits. | dan-petty/homelab#93. |
| [`prometheus-operator-crds`](prometheus-operator-crds/values.yaml) | `prometheus-operator-crds` from `https://prometheus-community.github.io/helm-charts` | Prometheus Operator CRDs: keep resource policy annotation. | dan-petty/homelab#819. |
| [`prometheus`](prometheus/values.yaml) | `prometheus` from `https://prometheus-community.github.io/helm-charts` | Prometheus server and Alertmanager: TSDB out-of-order window, OTLP receiver, dynamic rule loader sidecar, non-root security contexts, requests and limits. | dan-petty/homelab#819. |
| [`k8s-monitoring`](k8s-monitoring/values.yaml) | `k8s-monitoring` from `https://grafana.github.io/helm-charts` | Grafana Kubernetes Monitoring: cluster metrics, host metrics, pod logs via Loki (each new file from its first line, with the read positions on the node), node logs from journal, annotation autodiscovery, eBPF profiling, collectors and telemetry services. | dan-petty/homelab#819. |
| [`grafana`](grafana/values.yaml) | `grafana` from `https://grafana-community.github.io/helm-charts` | Grafana visualization platform: Recreate deployment strategy for SQLite database safety, non-root security context, namespaced RBAC, requests and limits. | dan-petty/homelab#91. |
| [`argo-cd`](argo-cd/values.yaml) | `argo-cd` from `https://argoproj.github.io/argo-helm` | Argo CD GitOps controller and server: non-root security contexts, requests and limits, Valkey replacement for Redis, probes and notification templates. | dan-petty/homelab#94. |
| [`argocd-image-updater`](argocd-image-updater/values.yaml) | `argocd-image-updater` from `https://argoproj.github.io/argo-helm` | Argo CD Image Updater: non-root security context, requests and limits, and metrics. | dan-petty/homelab#94. |
| [`mattermost-operator`](mattermost-operator/values.yaml) | `mattermost-operator` from `https://helm.mattermost.com` | Mattermost operator: non-root security context, read-only root filesystem, dropped capabilities. | dan-petty/homelab#93. |
| [`pyroscope`](pyroscope/values.yaml) | `pyroscope` from `https://grafana.github.io/helm-charts` | Grafana Pyroscope continuous profiling: monolithic mode, non-root security context, read-only root filesystem, requests and limits. | dan-petty/homelab#819. |

The upstream NetworkPolicies of `external-secrets` have the types `Ingress` and `Egress` in one
policy, so the template turns them off. The network policy controller of k3s lets an egress rule of
such a policy admit traffic that its ingress rules deny (dan-petty/devops-cli#6707). The template
adds one policy of one type for each pod through `extraObjects`. The egress destinations, such as
the API server and the providers, are values of one cluster, so the consumer adds the egress
policies. Helm replaces a list, so a consumer that sets `extraObjects` gives the policies of the
template again.

## trivy judgments

`.trivyignore.yaml` holds the written judgments of the trivy config scan of the K8s renders. Each
entry names one finding ID on the file of one object of one release, with a reason and an expiry
date. Only the owner accepts a CRITICAL finding. The job `k8s-validate` of CI gives the file to the
input `trivy-ignorefile` of `k8s-validate.yml`. trivy admits each entry only for its finding on the files
of its `paths`, and the test of `k8s-validate.sh` in dan-petty/github-workflows checks that each
entry admits only its finding on its object.

| Finding | Object | Expiry |
| --- | --- | --- |
| KSV-0041 | ClusterRole `external-secrets-controller`: the controller writes the Secret of each ExternalSecret in each namespace. | 2026-12-22 |
| KSV-0041 | ClusterRole `external-secrets-cert-controller`: the cert-controller writes the certificate Secret of the webhook. | 2026-12-22 |
| KSV-0114 | ClusterRole `external-secrets-cert-controller`: the cert-controller writes the CA bundle into the ValidatingWebhookConfigurations of ESO. | 2026-12-22 |
| KSV-0041 | ClusterRole `cloudnative-pg`: the operator manages Secrets for Postgres credentials and certificates. | 2026-12-23 |
| KSV-0053 | ClusterRole `cloudnative-pg`: the operator executes commands in PostgreSQL pods to manage failover and replication. | 2026-12-23 |
| KSV-0056 | ClusterRole `cloudnative-pg`: the operator manages Services and NetworkPolicies for clusters. | 2026-12-23 |
| KSV-0114 | ClusterRole `cloudnative-pg`: the operator updates webhook configurations for its admission webhook. | 2026-12-23 |
| KSV-0041 | ClusterRole `plugin-barman-cloud`: the plugin accesses object store credentials stored in Secrets. | 2026-12-23 |
| KSV-0041 | ClusterRole `argo-workflows-workflow-controller`: the workflow controller reads CA certificate Secrets. | 2026-12-23 |
| KSV-0053 | ClusterRole `argo-workflows-workflow-controller`: the workflow controller executes commands in step pods to monitor processes. | 2026-12-23 |
| KSV-0041 | ClusterRole `traefik-argocd`: Traefik reads TLS certificate Secrets for Ingress TLS termination. | 2026-12-23 |
| KSV-0041 | ClusterRoles `cert-manager-*`: the controller and cainjector manage TLS certificate and challenge Secrets. | 2026-12-23 |
| KSV-0114 | ClusterRole `cert-manager-cainjector`: the cainjector updates mutating and validating webhook configurations to inject CA bundles. | 2026-12-23 |
| KSV-0056 | ClusterRole `cert-manager-controller-challenges`: the challenges controller manages temporary solver Services and Ingresses. | 2026-12-23 |
| KSV-0041 | ClusterRole `k8s-monitoring-kube-state-metrics`: kube-state-metrics reads Secrets to report kube_secret_info telemetry. | 2026-12-23 |
| KSV-0009 | DaemonSet `k8s-monitoring-node-exporter`: node-exporter requires host networking to collect node network metrics. | 2026-12-23 |
| KSV-0010 | DaemonSet `k8s-monitoring-node-exporter`: node-exporter requires host PID namespace to collect host process metrics. | 2026-12-23 |
| KSV-0121 | DaemonSet `k8s-monitoring-node-exporter`: node-exporter mounts host filesystems to collect host metrics. | 2026-12-23 |
| KSV-0046 | ClusterRole `argo-cd-argocd-application-controller`: the application controller manages cluster resources. | 2026-12-23 |
| KSV-0044 | ClusterRole and Role `argo-cd-argocd-application-controller`: the application controller manages resources with wildcard verbs. | 2026-12-23 |
| KSV-0041 | ClusterRole `argo-cd-argocd-notifications-controller`: the notifications controller accesses Secret credentials for notifications. | 2026-12-23 |
| KSV-0046 | ClusterRole `argo-cd-argocd-server`: the server views and manages cluster resources. | 2026-12-23 |
| KSV-0053 | ClusterRole and Role `argo-cd-argocd-server`: the server executes commands in managed pods via web terminal. | 2026-12-23 |
| KSV-0041 | ClusterRole `mattermost-operator`: the operator manages Secrets for installation credentials. | 2026-12-23 |
| KSV-0045 | ClusterRole `mattermost-operator`: the operator uses wildcard verbs on installation custom resources. | 2026-12-23 |
| KSV-0046 | ClusterRole `mattermost-operator`: the operator manages installation custom resources. | 2026-12-23 |
| KSV-0056 | ClusterRole `mattermost-operator`: the operator configures networking resources for installations. | 2026-12-23 |

## kube-linter judgments

kube-linter has no ignore file. The shared workflow `k8s-validate.yml` runs it with the shared
`.kube-linter.yaml` and turns off a check only through its input `kube-linter-exclude`, which gives
each name to `kube-linter --exclude`. The job `k8s-validate` of CI turns off no check. The test
charts of the two upstream charts below run in their own jobs, so a turned-off check covers only
that chart. The reason of each exclusion is in a comment of `ci.yml` next to the exclusion. An
exclusion has no expiry date. On each bump of an upstream chart, an agent runs the strict call
without the exclusion of that chart. When it exits 0, the agent removes the exclusion in the same
pull request, and a second agent checks the pull request in one comment. When that review fails, the
agent retries once, then stops and comments the evidence.

| Job | Excluded check | Reason |
| --- | --- | --- |
| `k8s-validate-mattermost-operator` | `no-liveness-probe` | Upstream deployment template omits liveness probe. |
| `k8s-validate-mattermost-operator` | `no-readiness-probe` | Upstream deployment template omits readiness probe. |
| `k8s-validate-mattermost-operator` | `no-rolling-update-strategy` | Upstream deployment template omits update strategy. |
| `k8s-validate-mattermost-operator` | `non-existent-service-account` | Upstream serviceaccount template omits namespace. |
| `k8s-validate-mattermost-operator` | `unset-cpu-requirements` | Upstream deployment template hardcodes no resources. |
| `k8s-validate-mattermost-operator` | `unset-memory-requirements` | Upstream deployment template hardcodes no resources. |
| `k8s-validate-pyroscope` | `no-liveness-probe` | Upstream statefulset template omits liveness probe. |
| `k8s-validate-pyroscope` | `no-rolling-update-strategy` | Upstream statefulset template omits update strategy. |
