## MODIFIED Requirements

### Requirement: No workflow holds the cluster or the settings token
The repository MUST hold no workflow that plans or applies `tf/github/`, because a fork pull request of a public repository can start a workflow. The README of the root MUST name the `devops tf` commands that an agent runs, MUST say that the apply stays inside `devops tf converge`, and MUST give the review of the plan before the merge and of the drift check after the run.

#### Scenario: The README names the commands and no workflow plans the root
- **WHEN** the check runs `git grep -nE 'devops tf (init|plan|converge|drift) tf/github/dan-petty' tf/github/dan-petty/README.md` and `git grep -nE '(tofu|devops tf) (plan|apply)' -- .github/workflows`
- **THEN** the first command prints the commands of the README, and the second prints no line

#### Scenario: The README gives the review of the plan and of the drift check
- **WHEN** the check runs `git grep -n 'second agent' tf/github/dan-petty/README.md`
- **THEN** the command prints the line of the review of the plan before the merge and the line of the drift check after the run
