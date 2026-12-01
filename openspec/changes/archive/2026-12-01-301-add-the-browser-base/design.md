# Design: the Playwright browser server base

## Decisions
- **Home.** `k8s/bases/browser` of infra, in the form of `k8s/bases/crawl4ai`. Rejected: `k8s/devops/browser` of devops-cli, because dan-petty/devops-cli#7816 moved the third-party research workloads out of that product base.
- **Client label.** `browser-client: "true"`, the form of `crawl4ai-client`. Rejected: `devops.io/browser-client` with a list of namespaces, because a base holds no namespace of one environment.
- **Readiness.** An `httpGet` probe on `/`. Rejected: an exec probe with `node`, because `GET /` answers 200 also when `--path` is set.
- **Log.** The command sends stdout to `/dev/null`, because the start line of the server holds the secret path and the server has no option that removes it. Rejected: a filter pipe, because the shell then stays as the parent of the server and a filter must know the secret.
- **No liveness probe.** A restart ends each open session.
- **Lockstep.** A CI check, because Renovate merges an update after the checks pass. Rejected: a check at the start of the pod, because the update then reaches the cluster before it fails.
- **No derived image.** A derived image adds a build, a scan and a release for two npm packages.
