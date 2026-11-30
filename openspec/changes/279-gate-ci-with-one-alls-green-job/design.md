# Design

## Decisions
- **One job `gate` reports `CI gate` and needs `changes` and each check job.** It runs with `if: always()`, so it always reports one name, whether the other jobs run or are skipped. It does not need the job `k8s`: it needs `changes` and `k8s-validate`, the two jobs that `k8s` reports.
- **`allowed-skips` names each needed job that has a condition.** A path filter or a manual run skips these jobs. `private-data` runs on each event, so a skip of it fails the gate. A failure or a cancellation of any needed job fails the gate, also of `changes`: each check job is then skipped, and the failed `changes` still decides the result.
- **The job `k8s` stays.** The live ruleset requires `K8s`. A required check whose job is gone never reports, so each pull request would wait until a person changes the ruleset.
- **The declared required checks are `CI gate` and the title check, with the integration 15368.** Only GitHub Actions can then satisfy them. A new check job needs a line in `needs` of `gate` and no change of the ruleset.
- **The person changes the ruleset after each open pull request has a new head.** GitHub reads `ci.yml` of a pull request run from the merge of its head into `main`, but a merge to `main` starts no run. A pull request whose last run is older than the merge reports no `CI gate`, so it would wait for the required check.
- **`CodeQL` and `Analyze (actions)` need no required check.** The rule `code_scanning` of the ruleset holds the CodeQL result.
- **The job `actions` installs no `yq`.** Only the deleted test used it there. `mise.toml` keeps it for the job `K8s templates`.
- **The live check of the skipped jobs needs a pull request after the merge, or a manual run.** The path filter reads each file of a pull request, and this change touches `ci.yml`, so each job runs on its pull request. A manual run on the branch skips only `changes`. The first pull request that changes documents only shows the other skips.

## Rejected alternatives
- **Extend the Bash `case` to each job.** It is own code for a job that a maintained action does, and a test of it reads the workflow, which the owner does not want.
- **A step with `contains(needs.*.result, 'failure')` and `exit 1`.** It must list each bad result itself, and it passes a skipped `private-data`. alls-green refuses each result that the caller did not allow.
- **Remove or rename the job `k8s` in this change.** The live ruleset requires `K8s`, and a pull request cannot change a ruleset.
- **A test that compares `needs` of `gate` with the jobs of `ci.yml`.** It asserts the content of a workflow (owner decision). The comment of the job and README.md state the rule, and `actionlint` refuses a `needs` entry that names no job.
- **Keep the declared list empty and let `devops repos onboard` add each check.** The file then does not agree with the ruleset, and the list grows with each job.
