# Helm charts

Each folder `charts/<chart>/` is one Helm chart that infra writes. A chart holds no value of one
environment: its default values use `example.com`, and the consumer sets its own values.

Each chart has:

- `ci/*-values.yaml`: the values of each test render. `helm lint --strict` and `helm template`
  run once for each file.
- `tests/*_test.yaml`: the unit tests of [helm-unittest](https://github.com/helm-unittest/helm-unittest).

The job `k8s-validate` of CI lints, renders and tests each chart, and checks the rendered manifests
(README.md, "Checks"). To add a chart to CI, add its folder to the input `helm-charts` of the job
`k8s-validate` in `.github/workflows/ci.yml`. The chart `signed-images` has its own script instead,
`tests/test-signed-images-chart.sh`, which says why.

The README of each chart names its consumers.

| Chart | Content | Consumers |
| --- | --- | --- |
| `example` | One ConfigMap: the fixture of the checks. | None. |
| [`signed-images`](signed-images/README.md) | The rules of a cluster that runs only images with proof of where they were built: each rule names one image and the one GitHub Actions workflow that may build it. | None yet. |
| [`service-tenant`](service-tenant/README.md) | The tenant of one service repository: its Namespaces, its Argo CD AppProject, and the default-deny NetworkPolicies, the LimitRange and the Traefik Middleware `security-headers` of each namespace, and its ESO secret store when the entry asks for it. | None yet. dan-petty/infra#11 plans the first consumer. |
