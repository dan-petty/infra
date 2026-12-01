# Tasks

## 1. Add the dynamic YAML glob to the rule_files list of `helm/prometheus/values.yaml`

Kind: other. Reads: `helm/prometheus/values.yaml`, `helm/prometheus/test-chart/Chart.yaml`, `helm/README.md`, `README.md`, `mise.toml`. Changes: `helm/prometheus/values.yaml`.

- [x] 1.1 Add the line `- /etc/prometheus/rules/services/dynamic/*.yaml` to the `rule_files` list under `serverFiles.prometheus.yml` in `helm/prometheus/values.yaml`, directly below the kept line `- /etc/prometheus/rules/services/dynamic/*.yml`. Change no other line of `helm/prometheus/values.yaml`. Then prove each `.yaml` rule key of each labelled ConfigMap with `promtool check rules` before the key enters the cluster, and stop when one key fails, and run this check by hand: Run these steps on a workstation with a checkout of the repository and a clone of dan-petty/github-workflows at the tag of the pin of the CI workflow next to it. 1. Run `mise install --locked`, which needs a network. 2. Run the K8s run command of `README.md`, with the HELM_CHARTS input set to `helm/prometheus/test-chart`; it exits 0 and renders the values template under the dependency name prometheus. 3. Search the rendered Prometheus configuration for the dynamic YAML glob, the dynamic YML glob and the base YML glob; each line is there. 4. Run `promtool check rules` on each `.yaml` rule key of each labelled ConfigMap before the key enters the cluster, and stop when one command exits non-zero. 5. Run `git diff -- helm/prometheus/values.yaml`; it shows one added line and no other change.

## Criteria

- Group 1: Prometheus loads the rules of a ConfigMap key that ends in `.yaml`.
