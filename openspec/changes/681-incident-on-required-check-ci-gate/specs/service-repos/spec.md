## ADDED Requirements

### Requirement: The schema of the Application is pinned in the repository
The repository SHALL hold the schema of the Argo CD `Application` at
`tests/schemas/argoproj.io/application_v1alpha1.json`, a copy of
`argoproj.io/application_v1alpha1.json` of datreeio/CRDs-catalog at commit
`b2fda0af6c83ddb67f0f3190d0170c5daac622e6`. `tests/schemas/README.md` SHALL name that source, its
path and its commit.

#### Scenario: The copy is the catalog file at the commit
- **WHEN** an agent runs `git hash-object tests/schemas/argoproj.io/application_v1alpha1.json`
- **THEN** the command prints `e3f84ef58fa00c2a422862f53f0a6df1517d4746`, the blob of that file at that
  commit of datreeio/CRDs-catalog

#### Scenario: The fixture passes the JSON hook
- **WHEN** an agent runs `pre-commit run check-json --files tests/schemas/argoproj.io/application_v1alpha1.json`
- **THEN** the hook exits 0

### Requirement: The service-repos test reads the Application schema from the repository
`tests/test-service-repos.sh` SHALL validate each generated Application with the schema at
`tests/schemas/argoproj.io/application_v1alpha1.json`, and the validation MUST make no request for a
schema.

#### Scenario: Validation with each connection refused
- **WHEN** an agent runs `HTTPS_PROXY=http://127.0.0.1:9 tests/test-service-repos.sh`, which refuses
  each connection of kubeconform
- **THEN** kubeconform validates the 4 generated Applications from the schema of the repository, the
  test prints `Summary: 4 resources found in 4 files - Valid: 4, Invalid: 0, Errors: 0, Skipped: 0`
  and `58 of 58 cases passed`, and the command exits 0

#### Scenario: No test names a schema on the raw host
- **WHEN** an agent runs `git grep raw.githubusercontent.com -- tests`
- **THEN** the command prints nothing

### Requirement: An Application that does not conform to the schema fails the check
`tests/test-service-repos.sh` SHALL report a generated Application that does not conform to the
schema at `tests/schemas/argoproj.io/application_v1alpha1.json` as invalid and MUST fail when
kubeconform accepts one.

#### Scenario: An unknown field under spec
- **WHEN** a generated Application has an unknown field under `spec`
- **THEN** kubeconform reports the unknown property under `/spec`, exits non-zero, and the case
  `kubeconform refuses an Application with an unknown field` prints `ok`

#### Scenario: A field of the wrong type
- **WHEN** a generated Application sets `spec.project` to a list
- **THEN** kubeconform exits non-zero with `at '/spec/project': got array, want string`
