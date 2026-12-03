## MODIFIED Requirements

### Requirement: The dynamic rule folder loads a rule file that ends in .yaml
The values template `helm/prometheus/values.yaml` SHALL list the pattern `/etc/prometheus/rules/services/dynamic/*.yaml` in `serverFiles.prometheus.yml.rule_files`, and SHALL keep the patterns `/etc/prometheus/rules/services/base/*.yml` and `/etc/prometheus/rules/services/dynamic/*.yml`.

#### Scenario: The rendered configuration lists the dynamic YAML glob
- **WHEN** An agent runs the K8s run check of `README.md` with the input HELM_CHARTS set to the test chart of the prometheus folder, and that check runs `helm lint`, `helm template` and `helm unittest` on the values template under the dependency name prometheus.
- **THEN** The check exits 0, and the rendered Prometheus configuration lists the pattern `/etc/prometheus/rules/services/dynamic/*.yaml` under `rule_files`.

#### Scenario: The rendered configuration keeps the YML globs
- **WHEN** An agent runs the K8s run check of `README.md` with the input HELM_CHARTS set to the test chart of the prometheus folder, and that check runs `helm lint`, `helm template` and `helm unittest` on the values template.
- **THEN** The check exits 0, and the rendered Prometheus configuration keeps the patterns `/etc/prometheus/rules/services/base/*.yml` and `/etc/prometheus/rules/services/dynamic/*.yml` under `rule_files`.
