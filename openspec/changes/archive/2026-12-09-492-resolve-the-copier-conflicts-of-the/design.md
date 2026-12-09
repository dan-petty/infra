# Design

## Context

See `proposal.md`, "Why". The template of dan-petty/github-workflows renders `.github/labels.yml`, `github/repository.yaml`, `.github/CODEOWNERS` and the two callers `.github/workflows/pr-title.yml` and `.github/workflows/release.yml`. A Copier update merges the new render with the file of the repository, so a hand edit next to a changed template line makes a conflict.

## Decisions

- **Put each repository fact in an answer.** The answer `scope_descriptions` holds the description of each scope label, and the answer `required_checks` holds the check `CI gate`. The template then writes the same text on each update, and the next update has nothing to merge.
- **Take the render of the template for the three generated files.** The files hold no hand edit, so a later update changes only what the template changes.
- **Drop the labels of devops-cli from `.github/labels.yml`.** The package of devops-cli declares the type, priority, status, source and budget labels, and `devops repos onboard` creates them. The labels file of this repository holds the labels of this repository only, as its header says.
- **Fix the README text in the same change.** The text named files that the tree does not hold, and the scopes of the title check now come from the answer `scopes`. The documents stay true to the tree after the merge.

## Rejected alternatives

- **Resolve the two conflicts by hand in the update branch.** The next template update conflicts again at the same header lines, because the hand edits stay. The render check shows that the answers reproduce the files with no hand edit.
- **Close the Renovate update and keep v0.8.15.** The pin of the template stays behind, and the workflow callers keep the old release. The change lands the update instead.
- **Keep the labels of devops-cli in `extra_labels`.** The package of devops-cli already declares them, so a second copy in this repository can drift from it.

## Risks / Trade-offs

- A label that the labels file dropped could be missing on GitHub. `devops repos onboard` creates the labels of devops-cli, and GitHub keeps each existing label, so the drop deletes no label.
- The answers file now holds repository facts. A later change of a scope or a check goes through `copier update --data`, not through a generated file.

## Migration Plan

- The template update needs no step by a consumer. After the merge, Renovate rebases or closes the open update of the template, because `_commit` is v0.11.0.
- Rollback: revert the commit.

## Open Questions

None.
