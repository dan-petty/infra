# Tasks

## 1. The sidecar sends the reload request

Kind: other.

- [x] 1.1 Rename `RELOAD_URL` to `REQ_URL` and `RELOAD_METHOD` to `REQ_METHOD` in `helm/prometheus/values.yaml`
  - Verification: `$ HELM_CHARTS=helm/prometheus/test-chart mise exec -- scripts/k8s-validate.sh render` exits 0
  - Verification: run the sidecar image with the environment of the template and `METHOD=LIST` against a stand-in Kubernetes API with one rule ConfigMap. It sends one `POST /-/reload`.

## Workflow follow-up

- A consumer takes the release that holds the change.
- Pending a consumer: change a rule ConfigMap and see `prometheus_config_last_reload_success_timestamp_seconds` increase.
