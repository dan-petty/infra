# Design

## Decisions

- **Add the pointer to the existing `jsonPointers` entry of `ignoreApplicationDifferences`.**: The base already uses `jsonPointers` for `/spec/source/kustomize/images`. The pause changes one boolean, so the other fields of the sync policy stay under the control of the base.
- **Assert the pointer once for the base, outside the image branch of the test.**: The image branch runs only for an entry with images, but the pause must hold for every generated Application.
- **Put the pause rule in the existing `service-workloads` bullet of `docs/service-repos.md`.**: The bullet already states the ignore of `/spec/source/kustomize/images`.
- **Prove the scenario of the spec with a live check that starts with `kubectl`.**: The spec rule of this repository requires a validator command or a live check, and the Argo CD controller on the cluster is the only place where a pause is written back.
- **Start the live check after the infra release that holds the change, the bump of the `?ref=` of the consumer and the Argo CD sync.**: The consumer builds the base at a release tag of infra, so the cluster shows no change right after the merge.

## Rejected alternatives

- **Ignore the whole `/spec/syncPolicy/automated` block with `jqPathExpressions`.**: It hides drift of `prune` and `selfHeal`, and the pause changes one field only.
- **Patch the pause in the overlay of each consumer.**: Each consumer repeats the patch, and the issue asks the base to hold the pause for every environment.

## Security

The change crosses no trust boundary: it grants no permission, creates no resource and adds no network path. It lets a person pause automated sync of an Application, and it stops the set from turning sync on again. A person who forgets the pause leaves the Application out of sync with git, which the docs state. The case `the set keeps the pause of automated sync of each Application` of `tests/test-service-repos.sh` fails when the pointer goes from the ignore list.
