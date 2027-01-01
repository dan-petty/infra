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
| [`agentgateway`](agentgateway/values.yaml) | `agentgateway` from `oci://cr.agentgateway.dev/charts` | agentgateway controller: Pod Security restricted contexts, requests and limits, and a NetworkPolicy of its configuration port. Install the chart `agentgateway-crds` of the same version and `k8s/bases/gateway-api-crds` first (devops-cli ADR 0078). | dan-petty/homelab#1837. |
| [`traefik`](traefik/values.yaml) | `traefik` from `https://traefik.github.io/charts` | Traefik ingress controller: ClusterIP service, non-root security context, requests and limits. | dan-petty/homelab#89. |
| [`loki`](loki/values.yaml) | `loki` from `https://grafana-community.github.io/helm-charts` | Loki log aggregation service in Monolithic mode: TSDB storage, non-root security context, rolling update strategy, requests and limits. | dan-petty/homelab#93. |
| [`otel-collector`](otel-collector/values.yaml) | `opentelemetry-collector` from `https://open-telemetry.github.io/opentelemetry-helm-charts` | OpenTelemetry Collector deployment: non-root security context, read-only root filesystem, health check port, requests and limits. | dan-petty/homelab#93. |
| [`tempo`](tempo/values.yaml) | `tempo` from `https://grafana-community.github.io/helm-charts` | Grafana Tempo single-binary mode: non-root security context, read-only root filesystem, requests and limits. | dan-petty/homelab#93. |
| [`prometheus-operator-crds`](prometheus-operator-crds/values.yaml) | `prometheus-operator-crds` from `https://prometheus-community.github.io/helm-charts` | Prometheus Operator CRDs: keep resource policy annotation. | dan-petty/homelab#819. |
| [`prometheus`](prometheus/values.yaml) | `prometheus` from `https://prometheus-community.github.io/helm-charts` | Prometheus server and Alertmanager: TSDB out-of-order window, OTLP receiver, dynamic rule loader sidecar, non-root security contexts, requests and limits. | dan-petty/homelab#819. |
| [`k8s-monitoring`](k8s-monitoring/values.yaml) | `k8s-monitoring` from `https://grafana.github.io/helm-charts` | Grafana Kubernetes Monitoring: cluster metrics, host metrics, pod logs via Loki (each new file from its first line, with the read positions on the node), node logs from journal, annotation autodiscovery, eBPF profiling, collectors and telemetry services. | dan-petty/homelab#819. |
| [`grafana`](grafana/values.yaml) | `grafana` from `https://grafana-community.github.io/helm-charts` | Grafana visualization platform: Recreate deployment strategy for SQLite database safety, non-root security context, namespaced RBAC, a dashboard sidecar that sends no reload request (Grafana reads the dashboard folder at each provider `updateIntervalSeconds`, chart default 30 seconds), requests and limits. | dan-petty/homelab#91. |
| [`argo-cd`](argo-cd/values.yaml) | `argo-cd` from `https://argoproj.github.io/argo-helm` | Argo CD GitOps controller and server: non-root security contexts, requests and limits, Valkey replacement for Redis, probes and notification templates. | dan-petty/homelab#94. |
| [`argocd-image-updater`](argocd-image-updater/values.yaml) | `argocd-image-updater` from `https://argoproj.github.io/argo-helm` | Argo CD Image Updater: non-root security context, requests and limits, and metrics. | dan-petty/homelab#94. |
| [`mattermost-operator`](mattermost-operator/values.yaml) | `mattermost-operator` from `https://helm.mattermost.com` | Mattermost operator: non-root security context, read-only root filesystem, dropped capabilities. | dan-petty/homelab#93. |
| [`pyroscope`](pyroscope/values.yaml) | `pyroscope` from `https://grafana.github.io/helm-charts` | Grafana Pyroscope continuous profiling: monolithic mode, usage reports disabled, non-root security context, read-only root filesystem, requests and limits. | dan-petty/homelab#819. |
| [`actions-runner-controller`](actions-runner-controller/values.yaml) | `gha-runner-scale-set-controller` from `oci://ghcr.io/actions/actions-runner-controller-charts` | GitHub Actions Runner Controller: non-root security context, read-only root filesystem, health probe address, requests and limits. | dan-petty/homelab#1103. |
| [`dcgm-exporter`](dcgm-exporter/values.yaml) | `dcgm-exporter` from `https://nvidia.github.io/dcgm-exporter/helm-charts` | NVIDIA DCGM GPU metrics exporter: GPU tolerations, ServiceMonitor, probes, requests and limits. | dan-petty/homelab#1103. |
| [`descheduler`](descheduler/values.yaml) | `descheduler` from `https://kubernetes-sigs.github.io/descheduler/` | Kubernetes Descheduler CronJob: eviction strategies, Pod Security restricted context, requests and limits. | dan-petty/homelab#1103. |
| [`gha-runner-scale-set`](gha-runner-scale-set/values.yaml) | `gha-runner-scale-set` from `oci://ghcr.io/actions/actions-runner-controller-charts` | GitHub Actions ephemeral runner scale set: Kubernetes container mode, Pod Security baseline settings, runner resources. | dan-petty/homelab#1103. |
| [`k8up`](k8up/values.yaml) | `k8up` from `https://k8up-io.github.io/k8up` | K8up backup operator: opt-in PVC annotations, Pushgateway disabled, Pod Security restricted contexts, ServiceMonitor, requests and limits. | dan-petty/homelab#1103. |
| [`kured`](kured/values.yaml) | `kured` from `https://kubereboot.github.io/charts` | Kubernetes Reboot Daemon: reboot-required sentinel handling, Prometheus metrics, probes, requests and limits. | dan-petty/homelab#1103. |
| [`longhorn`](longhorn/values.yaml) | `longhorn` from `https://charts.longhorn.io` | Longhorn replicated block storage: Argo CD hook disabled, Retain reclaim policy, strict replica anti-affinity, labelled storage node scheduling, telemetry disabled. | dan-petty/homelab#1103. |
| [`nvidia-device-plugin`](nvidia-device-plugin/values.yaml) | `nvidia-device-plugin` from `https://nvidia.github.io/k8s-device-plugin` | NVIDIA Device Plugin and GPU Feature Discovery: `nvidia` RuntimeClass, GPU tolerations, NFD rolling updates, requests and limits. | dan-petty/homelab#1103. |
| [`open-webui`](open-webui/values.yaml) | `open-webui` from `oci://ghcr.io/open-webui/helm-charts` | Open WebUI: telemetry disabled, Pod Security restricted contexts, persistent volume annotations, probes, requests and limits. | dan-petty/homelab#1103. |
| [`qdrant`](qdrant/values.yaml) | `qdrant` from `https://qdrant.github.io/qdrant-helm` | Qdrant vector database: telemetry disabled, ClusterIP service, Pod Security restricted contexts, probes, requests and limits. | dan-petty/homelab#1103. |
| [`renovate`](renovate/values.yaml) | `renovate` from `https://renovatebot.github.io/helm-charts` | Self-hosted Renovate CronJob: Pod Security restricted contexts, concurrency policy, requests and limits. | dan-petty/homelab#1103. |
| [`seaweedfs-operator`](seaweedfs-operator/values.yaml) | `seaweedfs-operator` from `https://seaweedfs.github.io/seaweedfs-operator` | SeaweedFS Operator: CRDs enabled, cert-manager admission webhooks, baseline resources. | dan-petty/homelab#1103. |
| [`trivy-operator`](trivy-operator/values.yaml) | `trivy-operator` from `https://aquasecurity.github.io/helm-charts/` | Trivy Operator: vulnerability, config-audit, and RBAC scanners, built-in Trivy server, Pod Security restricted contexts, ServiceMonitor. | dan-petty/homelab#1103. |
| [`policy-controller`](policy-controller/values.yaml) | `policy-controller` from `oci://ghcr.io/sigstore/helm-charts` | The checker of Sigstore that refuses an image without proof of where it was built: an image that no rule names is refused, two checkers that stop one at a time, Pod Security restricted contexts, requests and limits. Its rules are the chart [`signed-images`](../charts/signed-images/README.md). | None yet. |

`otel-collector/values-ingest.yaml` is the public OTLP ingest overlay rendered after
`otel-collector/values.yaml` in the Argo CD Application `otel-ingest`; `tests/test-otel-ingest-values.sh`
renders both files with the latest upstream `opentelemetry-collector` chart and validates the
rendered collector configuration (#516). The job `K8s run` runs this script (README.md, "Checks").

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
| KSV-0056 | Role `seaweedfs-operator-manager-role`: the operator manages Services and Ingresses for SeaweedFS clusters. | 2027-01-07 |
| KSV-0109 | ConfigMap `trivy-operator-config`: boolean feature flags whose key names contain `SECRET`, not secret values. | 2027-01-07 |
| KSV-0005, KSV-0118 | DaemonSet `dcgm-exporter`: requires `CAP_SYS_ADMIN` and upstream security context for NVML GPU telemetry. | 2027-01-07 |
| KSV-0010, KSV-0017, KSV-0118 | DaemonSet `kured`: requires hostPID and privileged access to run `nsenter` against PID 1 for node reboots. | 2027-01-07 |
| KSV-0010, KSV-0014, KSV-0017, KSV-0118, KSV-0121 | DaemonSets, Deployments, and Job of `nvidia-device-plugin` and NFD: require host GPU device mounts, hostPID for MPS, and upstream security contexts. | 2027-01-07 |
| KSV-0041, KSV-0046, KSV-0053 | ClusterRoles `k8up-manager`, `k8up-edit`, `k8up-view`, `k8up-executor`: read backup Secrets, aggregate CRD roles, and execute pre-backup commands in pods. | 2027-01-07 |
| KSV-0041, KSV-0045, KSV-0050, KSV-0114, KSV-0014, KSV-0017, KSV-0056, KSV-0118 | ClusterRoles, Roles, and workloads of `longhorn`: manage storage Secrets, CRDs, webhooks, engine pods, Services, and privileged iSCSI block attachment. | 2027-01-07 |
| KSV-0041 | ClusterRole `policy-controller-webhook`: the checker reads the pull secret of a pod to read the proof of its image from the registry. | 2027-01-31 |
| KSV-0114 | ClusterRole `policy-controller-webhook`: the checker writes its certificate into its own three webhook configurations. | 2027-01-31 |
| KSV-0118 | Job `leases-cleanup` of `policy-controller`: the chart has no value for the pod context; the container is restricted. | 2027-01-31 |

## kube-linter judgments

kube-linter has no native ignore file. The shared workflow `k8s-validate.yml` runs it with the
shared `.kube-linter.yaml` and reads an optional `.kube-linter-exclude` file inside a Helm chart
directory (`helm/<chart>/test-chart/.kube-linter-exclude`). Each non-comment line gives one check
name to `kube-linter --exclude` for that chart only. All other charts run in the same `k8s-validate`
job with no exclusions. The reason for each exclusion is documented in comments inside the
`.kube-linter-exclude` file and in the table below. An exclusion has no expiry date. On each bump of
an upstream chart, an agent tests the chart without its `.kube-linter-exclude` entries and removes
any check that no longer triggers.

| Chart | Excluded check | Reason |
| --- | --- | --- |
| `mattermost-operator` | `no-liveness-probe` | Upstream deployment template omits liveness probe. |
| `mattermost-operator` | `no-readiness-probe` | Upstream deployment template omits readiness probe. |
| `mattermost-operator` | `no-rolling-update-strategy` | Upstream deployment template omits update strategy. |
| `mattermost-operator` | `non-existent-service-account` | Upstream serviceaccount template omits namespace. |
| `mattermost-operator` | `unset-cpu-requirements` | Upstream deployment template hardcodes no resources. |
| `mattermost-operator` | `unset-memory-requirements` | Upstream deployment template hardcodes no resources. |
| `pyroscope` | `no-liveness-probe` | Upstream statefulset template omits liveness probe. |
| `pyroscope` | `no-rolling-update-strategy` | Upstream statefulset template omits update strategy. |
| `actions-runner-controller` | `liveness-port`, `readiness-port`, `no-rolling-update-strategy` | Upstream controller deployment binds probes on `:8081` without a containerPort and exposes no update strategy value. |
| `seaweedfs-operator` | `no-rolling-update-strategy` | Upstream deployment template exposes no update strategy value. |
| `policy-controller` | `job-ttl-seconds-after-finished`, `no-liveness-probe`, `no-readiness-probe`, `non-isolated-pod`, `pdb-unhealthy-pod-eviction-policy` | Upstream chart has no value for these settings of its PodDisruptionBudget and its cleanup hook Job, and no NetworkPolicy. |
| `trivy-operator` | `no-rolling-update-strategy` | Upstream deployment and server statefulset templates expose no update strategy value. |
| `dcgm-exporter` | `privilege-escalation-container`, `run-as-non-root` | Upstream GPU exporter DaemonSet runs as root with `SYS_ADMIN` for NVML telemetry. |
| `kured` | `host-pid`, `privilege-escalation-container`, `privileged-container`, `run-as-non-root` | Upstream reboot DaemonSet requires hostPID and privileged mode to invoke `nsenter` on PID 1. |
| `nvidia-device-plugin` | `host-pid`, `no-liveness-probe`, `no-read-only-root-fs`, `no-readiness-probe`, `no-rolling-update-strategy`, `privilege-escalation-container`, `privileged-container`, `run-as-non-root`, `sensitive-host-mounts` | Upstream GPU device plugin and bundled NFD DaemonSets require host GPU mounts and privileged access, and omit upstream probes. |
| `k8up` | `env-var-secret`, `job-ttl-seconds-after-finished`, `no-liveness-probe`, `no-readiness-probe`, `no-rolling-update-strategy` | Upstream operator Deployment omits probes and update strategy; cleanup hook Job omits TTL. |
| `longhorn` | `dangling-service`, `job-ttl-seconds-after-finished`, `no-liveness-probe`, `no-read-only-root-fs`, `no-readiness-probe`, `no-rolling-update-strategy`, `privilege-escalation-container`, `privileged-container`, `run-as-non-root`, `unset-cpu-requirements`, `unset-memory-requirements` | Upstream storage DaemonSets and Deployments require privileged host iSCSI access and omit probes, read-only root filesystems, and resource limits. |
