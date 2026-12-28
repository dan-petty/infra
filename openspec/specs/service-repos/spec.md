# service-repos Specification

## Purpose

The service-repos base renders the Applications of a services entry and the annotations that Argo CD Image Updater reads from them, so a new image digest reaches the service.

## Requirements

### Requirement: Force-update annotation for each image alias
The `templatePatch` of `service-workloads` SHALL write the annotation `argocd-image-updater.argoproj.io/<alias>.force-update` with the value `"true"` for each image alias of a services entry.

#### Scenario: Entry with image aliases
- **WHEN** after the infra release that holds this change, the bump of the `?ref=` of the consumer and the Argo CD sync, an agent runs `kubectl -n argocd get application <name> -o yaml` for an entry with images
- **THEN** the annotations of the Application hold the key `argocd-image-updater.argoproj.io/<alias>.force-update` with the string value `"true"` for each alias of the entry

### Requirement: Only the annotations of the images
Of the annotations with the prefix `argocd-image-updater.argoproj.io/`, a service Application MUST hold only the `image-list`, `write-back-method`, `update-strategy` and `force-update` annotations of its images. An annotation that another controller writes, such as `notified.notifications.argoproj.io` of Argo CD Notifications, is not in this set.

#### Scenario: No other annotation of Image Updater
- **WHEN** after the sync an agent runs `kubectl -n argocd get application <name> -o yaml` for an entry with N image aliases
- **THEN** the Application holds 2 x N + 2 annotations with the prefix `argocd-image-updater.argoproj.io/`: the image list, the write-back method, and one update-strategy and one force-update annotation for each alias

### Requirement: New digest of a pushed tag
A service Application MUST show the new digest of a pushed tag in `spec.source.kustomize.images`.

#### Scenario: Live proof of one image update
- **WHEN** after the sync an agent records the digest in `spec.source.kustomize.images` of an entry with one image, pushes a new image to the tag that the entry names (for example `main`), and runs `kubectl -n argocd logs deploy/argocd-image-updater-controller | grep 'imageUpdater_name=service-repos' | grep images_considered` and `kubectl -n argocd get application <name> -o yaml`
- **THEN** the log shows `images_considered=1` and the Application holds the new digest, which differs from the recorded one, in `spec.source.kustomize.images`

### Requirement: Pause of automated sync holds
The ApplicationSet `service-workloads` SHALL list `/spec/syncPolicy/automated/enabled` together with `/spec/source/kustomize/images` in the `jsonPointers` of its `ignoreApplicationDifferences`, so a pause of automated sync of a generated Application stays until the field is set back to `true`.

#### Scenario: Rendered ignore list holds the pause pointer
- **WHEN** an agent runs `kustomize build k8s/bases/service-repos | yq 'select(.metadata.name == "service-workloads").spec.ignoreApplicationDifferences[].jsonPointers[]'`
- **THEN** the output lists `/spec/source/kustomize/images` and `/spec/syncPolicy/automated/enabled`, and the command exits 0

#### Scenario: Pause holds on the cluster
- **WHEN** after the infra release that holds this change, the bump of the `?ref=` of the consumer and the Argo CD sync, `spec.syncPolicy.automated.enabled: false` is set on a generated Application of `service-workloads`, waits past the reconcile interval of the ApplicationSet, and runs `kubectl -n argocd get application <name> -o jsonpath='{.spec.syncPolicy.automated.enabled}'`
- **THEN** the command shows `false`, and the value changes only when the field is set back to `true`

### Requirement: Each tenant namespace names its repository
The chart `service-tenant` SHALL give each Namespace of a services entry, and its store namespace, the labels `roadmap.devops-cli/owner` and `roadmap.devops-cli/repo` with the last two names of the path of `repoURL`, in lower case and without `.git`. It SHALL set neither label when the path does not give two names that are both label values.

#### Scenario: A repository URL with an owner
- **WHEN** `untt charts/service-tenant` renders an entry with `repoURL` `https://git.example.com/Example-Owner/Example.Site.git`
- **THEN** each Namespace has the owner `example-owner` and the repository `example.site`

#### Scenario: A repository URL with no owner
- **WHEN** `untt charts/service-tenant` renders an entry whose `repoURL` path holds one name
- **THEN** no Namespace has a repository label

### Requirement: A tenant namespace names its public hosts
The chart `service-tenant` SHALL give a Namespace the label `public-ingress-routes: "true"` and the annotation `public-ingress-hostnames` only when its entry sets `publicRoutes.hostnames`. The annotation SHALL hold the hosts of the list, separated by commas. The schema MUST refuse an empty list and a host with a wildcard.

#### Scenario: A namespace with public hosts
- **WHEN** `untt charts/service-tenant` renders an entry with `publicRoutes.hostnames` on one of two namespaces
- **THEN** only that Namespace has the label and the annotation

#### Scenario: A list that gives no exact host
- **WHEN** `untt charts/service-tenant` renders an entry with an empty list or with the host `*.example.com`
- **THEN** the render fails

### Requirement: The service-repos test reads the Application schema from the devtools image
`tests/test-service-repos.sh` SHALL validate each generated Application with the schema location
`/usr/local/share/kubeconform/crds/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json` of
the devtools image, and MUST name no schema location on the network.

#### Scenario: Validation with each connection refused
- **WHEN** an agent runs `HTTPS_PROXY=http://127.0.0.1:9 tests/test-service-repos.sh` in a devtools
  image that holds `/usr/local/share/kubeconform`, which refuses each connection of kubeconform
- **THEN** kubeconform validates the 4 generated Applications from the schema of the image, the
  test prints `Summary: 4 resources found in 4 files - Valid: 4, Invalid: 0, Errors: 0, Skipped: 0`
  and `58 of 58 cases passed`, and the command exits 0

#### Scenario: No test names a schema on the raw host
- **WHEN** an agent runs `git grep raw.githubusercontent.com -- tests`
- **THEN** the command prints nothing

### Requirement: An Application that does not conform to the schema fails the check
`tests/test-service-repos.sh` SHALL report a generated Application that does not conform to the
schema in the devtools image as invalid and MUST fail when kubeconform accepts one.

#### Scenario: An unknown field under spec
- **WHEN** a generated Application has an unknown field under `spec`
- **THEN** kubeconform reports the unknown property under `/spec`, exits non-zero, and the case
  `kubeconform refuses an Application with an unknown field` prints `ok`

#### Scenario: A field of the wrong type
- **WHEN** a generated Application sets `spec.project` to a list
- **THEN** kubeconform exits non-zero with `at '/spec/project': got array, want string`
