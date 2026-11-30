## ADDED Requirements

### Requirement: The check K8s reports the Kubernetes validation
The job `k8s` of `.github/workflows/ci.yml` SHALL need the jobs `changes` and `k8s-validate`, run with `if: always()` and report the check `K8s`. It SHALL fail when `changes` or `k8s-validate` ends with a result other than success or skipped.

#### Scenario: The validation runs
- **WHEN** a pull request changes the Kubernetes files and the validation succeeds
- **THEN** the check `K8s` reports success

#### Scenario: The validation is skipped
- **WHEN** a pull request changes no Kubernetes file
- **THEN** the check `K8s` reports success

#### Scenario: The validation fails or is cancelled
- **WHEN** the validation or the job `changes` fails or is cancelled
- **THEN** the check `K8s` fails

### Requirement: One gate check reports the result of every check job
The job `gate` of `.github/workflows/ci.yml` SHALL report the check `CI gate`, run with `if: always()` and need the job `changes` and each job that runs a check. It SHALL fail when a needed job fails or is cancelled, or when the job `private-data` does not succeed. It SHALL pass when each needed job succeeds or, for a job other than `private-data`, is skipped. `github/repository.yaml` SHALL require the checks `CI gate` and `PR title / Semantic PR title` of GitHub Actions in the ruleset `main`.

#### Scenario: A change of documents only
- **WHEN** a pull request changes only `README.md`
- **THEN** the live run shows each check job with a path filter as skipped and the check `CI gate` as success

#### Scenario: A manual run
- **WHEN** a person starts `ci.yml` with `workflow_dispatch`
- **THEN** the live run shows the job `Changes` as skipped, each check job runs, and `CI gate` reports their result

#### Scenario: A check job fails
- **WHEN** a commit of a pull request holds a YAML file that `yamllint --strict` refuses
- **THEN** the live run shows the check `YAML` and the check `CI gate` as failure

#### Scenario: A needed job that does not exist
- **WHEN** `mise exec -- actionlint` reads an entry of `needs` of `gate` that names no job
- **THEN** it exits non-zero

## REMOVED Requirements

### Requirement: A conditional reusable workflow call reports one check name
**Reason**: The check `CI gate` reports one name for every check job, and the test that the scenario "A call with no reporting job" ran does not exist.
**Migration**: The requirement "The check K8s reports the Kubernetes validation" keeps the three scenarios of the check `K8s`.
