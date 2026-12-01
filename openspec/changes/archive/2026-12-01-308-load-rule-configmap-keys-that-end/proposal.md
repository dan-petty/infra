# Proposal

## Why

Prometheus loads the rules of the labelled ConfigMaps that the rule-loader sidecar writes. The `rule_files` list of `helm/prometheus/values.yaml` holds the `*.yml` pattern of the dynamic folder only. A ConfigMap key that ends in `.yaml` never loads, and Prometheus reports no error. Issue #308 asks the values template to load those keys.

## What Changes

- Add the line `- /etc/prometheus/rules/services/dynamic/*.yaml` to the `rule_files` list under `serverFiles.prometheus.yml` in `helm/prometheus/values.yaml`, directly below the kept line `- /etc/prometheus/rules/services/dynamic/*.yml`.
- Keep the patterns `/etc/prometheus/rules/services/base/*.yml` and `/etc/prometheus/rules/services/dynamic/*.yml`, so a ConfigMap key that ends in `.yml` still loads.
- Add the requirement `The dynamic rule folder loads a rule file that ends in .yaml` to the existing capability `prometheus-rule-loader`.
- Prove the render with the K8s run check of the repository, because the step pod holds no `helm` and no `kustomize`.
- Prove each `.yaml` rule key with `promtool check rules` before the key enters the cluster, with the pinned `promtool` of `mise.toml`, as a person step of group 1.
- Leave the chart version comment at the top of `helm/prometheus/values.yaml` unchanged, because the issue asks for the glob pattern only.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `prometheus-rule-loader`: The dynamic rule folder loads a rule file that ends in .yaml

## Impact

- Code: `helm/prometheus/values.yaml`

## Feasibility

- The probe of the issue answered, word for word: "The path `helm/prometheus/values.yaml` is a file of the staging commit.", so the values template that the change edits exists at the staged commit.
- The probe answered, word for word: "The path `alerts.yaml` is no file of the staging commit. No commit in the history deleted or renamed it.", so the consumer key is no path of the repository and no task text names it in a code span.
- `read_file` of `helm/prometheus/values.yaml` lines 200 to 222 showed `helm/prometheus/values.yaml:209:rule_files:`, `helm/prometheus/values.yaml:214:- /etc/prometheus/rules/services/base/*.yml` and `helm/prometheus/values.yaml:215:- /etc/prometheus/rules/services/dynamic/*.yml`, and no entry of the list ends in `.yaml`, so the premise of the issue holds.
- `read_file` of `helm/prometheus/values.yaml` lines 1 to 95 showed `helm/prometheus/values.yaml:43:mountPath: /etc/prometheus/rules/services/dynamic`, `helm/prometheus/values.yaml:46:mountPath: /etc/prometheus/rules/services/base`, `helm/prometheus/values.yaml:51:image: kiwigrid/k8s-sidecar:2.14.3`, `helm/prometheus/values.yaml:66:- name: FOLDER`, `helm/prometheus/values.yaml:67:value: /etc/prometheus/rules/services/dynamic` and `helm/prometheus/values.yaml:87:mountPath: /etc/prometheus/rules/services/dynamic`, so the sidecar writes each labelled ConfigMap key as a file in the dynamic folder under the key name, and the base folder holds the static placeholder only.
- The same read showed `helm/prometheus/values.yaml:74:- name: REQ_URL`, `helm/prometheus/values.yaml:76:- name: REQ_METHOD` and `helm/prometheus/values.yaml:77:value: POST`, so the sidecar of the related item #307 sends the reload request already and the missing glob is the only gap.
- `read_issue` of #307 answered "#307 issue, closed (completed): fix(helm): reload Prometheus when a rule ConfigMap changes" and "Closed by merged pull request #312.", so that related item is delivered and this change depends on nothing of it.
- `read_file` of `helm/prometheus/test-chart/Chart.yaml` showed `helm/prometheus/test-chart/Chart.yaml:5:- name: prometheus` and `helm/prometheus/test-chart/Chart.yaml:6:version: 31.0.1`, while `helm/prometheus/values.yaml:2:Chart: prometheus-community/prometheus (29.47.2)` names an older version, so the test chart renders the values template under the dependency name prometheus at the pinned version 31.0.1.
- `list_files` of `helm/prometheus/test-chart` returned `.helmignore`, `Chart.lock`, `Chart.yaml`, `templates` and `values.yaml` and no `tests` folder, and `helm/README.md:22:The unit tests of the template are in `test-chart/tests/`.` shows where a case file would live, so the plan adds no case file and no test reads the values template.
- `read_file` of `helm/README.md` lines 1 to 25 showed `helm/README.md:15:The job `k8s-validate` of CI lints, renders and checks the test chart with the reusable workflow` and `helm/README.md:20:dependency, and gives that file to `helm lint`, `helm template` and `helm unittest`.`, so the shared K8s job renders the values template through the test chart.
- `read_file` of `README.md` lines 178 to 200 showed `README.md:185:To run a job locally, run its command from the repository root.` and the row `README.md:193:| K8s run |`, whose command runs the script of dan-petty/github-workflows with `mise exec --`, so a person runs the K8s run check on a workstation with a clone of that repository next to the checkout.
- `read_file` of `.github/workflows/ci.yml` lines 140 to 205 showed `.github/workflows/ci.yml:150:name: K8s run`, `.github/workflows/ci.yml:191:helm/prometheus/test-chart` in the `helm-charts` input, `.github/workflows/ci.yml:198:promtool-rules: |` and `.github/workflows/ci.yml:144:helm lint, helm unittest and`, so the job lints and renders the prometheus test chart and checks one rule file of the repository with promtool.
- `read_file` of `mise.toml` lines 1 to 23 showed `mise.toml:11:helm = "4.3.2"`, `mise.toml:15:kustomize = "5.8.3"` and `mise.toml:18:promtool = "3.16.0"`, so the checks run the pinned helm, kustomize and promtool.
- The fix of the problem: the earlier plan carried a second requirement whose only scenario named the command `promtool check rules` and no path of the repository, and the check answered "Scenario 'The YAML rule key passes promtool before it enters the cluster' of requirement 'Each YAML rule key passes promtool check rules before the key enters the cluster' has no behavior task." The new delta holds no such scenario, and the promtool proof stays as step 4 of the process of group 1.
- `list_files` of `src` answered "The commit holds no directory src.", so no behavior group can change a Python file here and no behavior test can name a scenario of this change.
- Runner capability of the group: `mise` is no tool of the runner image, and `helm` and `kustomize` are `NOT_IN_RUNNER` with the reason "No check, hook, test or job of the gate runs it.", so the step pod cannot render the chart and the group gives a `process` that a person runs on a workstation with the pinned helm.
- Pod setting of the group: the default pod of the job, with no extra setting, because the group runs no command in the pod and gives the manual steps of the check.
- Runner capability of the promtool step: `promtool` is a tool of the runner image, and `promtool check rules` reads one rule file and needs no cluster and no network.
- Failure classes: a non-zero exit of the K8s run check or of `promtool check rules` is `lint`, a missing tool of the workstation is `refused_tool`, and a network failure of `mise install --locked` or of the chart download is `provider`.
- Preconditions of the manual check: a checkout of the repository, a clone of dan-petty/github-workflows at the tag of the pin of `.github/workflows/ci.yml` next to it, and a network for `mise install --locked` and for the chart download from the prometheus-community chart repository. The plan calls no function whose arguments need a checkout, a client or a network.
- First checks against the real system: `mise install --locked`, then the K8s run command of `README.md:193:| K8s run |` with the HELM_CHARTS input set to `helm/prometheus/test-chart`, then `promtool check rules` on each `.yaml` rule key, then `git diff -- helm/prometheus/values.yaml`.
- The refine block chose the dynamic `*.yaml` pattern, the kept `*.yml` patterns and the pinned `promtool check rules` gate; the plan carries each choice into `decisions` and each rejected option into `rejected`.
- `overlaps` lists #289, which changes `.github/workflows/ci.yml`; this change edits `helm/prometheus/values.yaml` only, so the two changes share no file.
- `find_issues` with "prometheus rule_files" listed only "#308 open fix(helm): load rule ConfigMap keys that end in .yaml", so no other open item changes the values template.
- `read_spec` of `prometheus-rule-loader` gave the purpose "The Prometheus values template loads the alert and recording rules that a consumer gives as labelled ConfigMaps, with no manual step" and the requirement `A rule file change reloads Prometheus`, so the delta adds one requirement to that capability and creates no capability.
- The issue body holds the heading `## Acceptance criteria` with one item, so `criteria` holds one entry.

## Existing Tool Considered

Prometheus `rule_files` glob patterns are in use and cover the need; the change adds no tool and builds no code.

## Dependencies

- #289: it changes `.github/workflows/ci.yml`, the workflow that the issue cites at line 198; this change edits `helm/prometheus/values.yaml` only, so the two changes share no file.
