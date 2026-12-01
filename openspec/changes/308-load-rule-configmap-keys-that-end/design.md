# Design

## Decisions

- **Add the dynamic `*.yaml` pattern only, and no pattern of the base folder.**: `helm/prometheus/values.yaml:67:value: /etc/prometheus/rules/services/dynamic` and `helm/prometheus/values.yaml:87:mountPath: /etc/prometheus/rules/services/dynamic` show that the rule-loader sidecar writes into the dynamic folder, so one pattern fixes the reported case with the smallest change.
- **Keep each existing `rule_files` pattern.**: `helm/prometheus/values.yaml:214:- /etc/prometheus/rules/services/base/*.yml` and `helm/prometheus/values.yaml:215:- /etc/prometheus/rules/services/dynamic/*.yml` load today's keys, and a replacement would stop loading a key that ends in `.yml`.
- **Use the pinned `promtool check rules` gate for each `.yaml` rule key, with no validation sidecar.**: `mise.toml:18:promtool = "3.16.0"` pins the tool and `.github/workflows/ci.yml:198:promtool-rules: |` runs it on a rule file of the repository, so the gate needs no new image, code or resource.
- **Keep the promtool proof of each `.yaml` key as step 4 of the process of group 1, and not as a requirement scenario.**: The key lives in a consumer cluster, and `list_files` of the root returned 31 entries with no `src`, so no behavior test can name such a scenario; the check refused the earlier scenario with "has no behavior task."
- **Add one requirement to the existing capability `prometheus-rule-loader`.**: `read_spec` of `prometheus-rule-loader` gives the purpose "The Prometheus values template loads the alert and recording rules that a consumer gives as labelled ConfigMaps, with no manual step", which already names this values template.
- **Prove the render with the K8s run check of `README.md`, and not with a devops gate command.**: `README.md:193:| K8s run |` gives the K8s run command, and `helm` and `kustomize` are `NOT_IN_RUNNER` with the reason "No check, hook, test or job of the gate runs it.", so the devops gate renders no Helm chart.
- **Leave the chart version comment at the top of the values template unchanged.**: `helm/prometheus/values.yaml:2:Chart: prometheus-community/prometheus (29.47.2)` names an older version than `helm/prometheus/test-chart/Chart.yaml:6:version: 31.0.1`, and the issue asks for the glob pattern only.

## Rejected alternatives

- **Replace the `*.yml` patterns with `*.yaml`.**: `helm/prometheus/values.yaml:215:- /etc/prometheus/rules/services/dynamic/*.yml` loads a key that ends in `.yml` today, so a replacement stops loading that key.
- **Add the `*.yaml` pattern of the base folder too.**: `helm/prometheus/values.yaml:46:mountPath: /etc/prometheus/rules/services/base` mounts the static item `rules-placeholder.yml`, and no sidecar writes into that folder.
- **Add a validation sidecar for the rule files.**: `mise.toml:18:promtool = "3.16.0"` and `.github/workflows/ci.yml:198:promtool-rules: |` already run the rule check, so a new sidecar adds an image, resources and a failure mode to each deployment.
- **Keep the second requirement with a scenario that names the file `mise.toml` and the pinned tool.**: The check answered "Scenario 'The YAML rule key passes promtool before it enters the cluster' of requirement 'Each YAML rule key passes promtool check rules before the key enters the cluster' has no behavior task.", and a scenario that names a file needs a behavior test that this repository cannot hold.
- **Add a helm unittest case file that asserts the rendered glob.**: `list_files` of `helm/prometheus/test-chart` returned no `tests` folder, `helm` is `NOT_IN_RUNNER`, and no test asserts a value of a config file.
- **Leave the promtool proof of each `.yaml` key out of the plan.**: The issue says "First prove that each file of that kind passes `promtool check rules`, because one invalid file stops a configuration load.", so step 4 of the group runs it before the key enters the cluster.
- **Update the chart version comment to 31.0.1.**: `helm/prometheus/values.yaml:2:Chart: prometheus-community/prometheus (29.47.2)` and `helm/prometheus/test-chart/Chart.yaml:6:version: 31.0.1` differ, but the issue asks for the glob pattern only.
- **Add a new capability for the glob pattern.**: `read_spec` of `prometheus-rule-loader` gives the purpose "The Prometheus values template loads the alert and recording rules", which already covers this values template.
