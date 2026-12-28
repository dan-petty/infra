## ADDED Requirements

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
