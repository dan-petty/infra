# Design

## Decisions

- infra adds no rule to the shared guard. The exceptions of the copy for `.terraform/`, `.ansible/` and
  chart archives covered output that `.gitignore` lists. CI scans a fresh checkout, and the hook reads
  staged changes, so neither sees this output. A local scan of the folder does see it, so the README also
  gives the command that scans only the new commits.
- One call of the guard is enough. The job `private-data` of `ci.yml` stays, because the ruleset requires
  `CI gate` and not `Private-data guard / Scan`, so this job is the one that stops a merge. The file
  `private-data.yml` ran the same guard a second time on each pull request. The template answer
  `private_data_workflow` leaves it out.
- `check-merge-conflict` has `--assume-in-merge`, and `check-added-large-files` has `--enforce-all`. Without
  them, both hooks find nothing in CI: no merge is in progress there, and no file is staged.
- `check-yaml` leaves out the templates of the Helm charts and one Ansible test with the tag `!unsafe`.
  `check-shebang-scripts-are-executable` leaves out the `.j2` templates, whose role sets the mode.
- infra takes no hook of commitizen. A squash merge takes the title of the pull request, and the required
  check `PR title / Semantic PR title` reads it.

## Rejected alternatives

- A config of infra that extends the shared rules: it would hold no rule.
- A copy that a check compares with the shared file: the shared workflow and hook need no copy.
