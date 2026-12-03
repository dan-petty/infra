# Design

## Decisions

- **Add two names to the includeMetrics list of clusterMetrics.kube-state-metrics.** The list tunes the scrape of the alloy-metrics collector, as for the container start series. The chart default list holds neither name, so one entry for each name is all the change needs.
- **Place each name next to its sibling.** `kube_endpoint_address` follows `kube_endpoint_info`. `kube_service_spec_type` follows `kube_service_info`. A reader finds the series of one object together.
- **Keep out `kube_endpoint_address_available` and `kube_endpoint_address_not_ready`.** The kube-state-metrics docs at v2.20.0, the version of the chart, list no such families. The `ready` label of `kube_endpoint_address` gives the same information, so an alert reads `kube_endpoint_address{ready="true"}`.
- **Change no collector argument.** The Deployment already runs the `services` and `endpoints` collectors.
- **Prove the entry with the shared K8s validation, and read the names in the rendered ConfigMap.** The script `scripts/k8s-validate.sh` of dan-petty/github-workflows renders the test chart with the values template and runs the checks. A search of the rendered objects for the two names can fail when an entry is missing.
- **Leave the live proof of the series to a person after the release.** A series in the Prometheus of a consumer needs a release tag and a cluster. The tasks carry it as a Pending-a-person line.
- **Keep the entries in the shared values template.** A consumer that sets its own `includeMetrics` list replaces this list, so it must repeat each entry. The change names no consumer file.

## Rejected alternatives

- **Add a helm unittest case that matches the two names in the rendered ConfigMap.** The file `openspec/config.yaml` says that the scenario of a config file names a validator command or a live check, never a test that reads a value of the file. The earlier change of the container start series rejected the same case for the same reason. The case would hold a value of the list, so each later edit of the list would also edit the case.
- **Add all four families that the issue names.** Two of them, `kube_endpoint_address_available` and `kube_endpoint_address_not_ready`, are not in kube-state-metrics v2.20.0, so the collector would keep a name that no series has.
- **Set useDefaultAllowList to false and list every kube-state-metrics metric.** That turns off the names that the chart adds, so existing dashboards lose series.
- **Add a raw argument to the kube-state-metrics Deployment.** The chart owns the Deployment settings, and the scrape keep rule is the filter, so an argument would not change which series reach Prometheus.
