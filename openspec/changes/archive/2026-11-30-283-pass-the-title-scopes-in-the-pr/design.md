# Design

## Decisions
- **The caller pins the commit of `v0.4.0` with the tag in a comment.** This is the form of a digest pin of the github-actions manager of Renovate (README.md, "Pin a release").
- **The caller holds the scopes as a list, one on each line, in sort order.** This is the form of the caller that the repository template of dan-petty/github-workflows renders.
- **The list is each `scope/*` label of `.github/labels.yml` and `ci`, `deps`, `docs`, `main` and `spec`.** `v0.3.2` computed this set from the labels file, so no title changes its result.
- **The job grants `pull-requests: read` only.** The called job asks for no other permission.
- **Only the pin of the title caller moves.** The new required input blocks only this pin. The workflows of the other two pins do not change in `v0.4.0`.

## Rejected alternatives
- **A job of infra that reads the labels file and passes the list to the call.** It needs a checkout, `yq`, an output and a second job in the caller. `v0.4.0` removed this work from the reusable workflow.
- **A render of the caller with the repository template.** infra holds no render of the template and no `.copier-answers.yml` (README.md, "Pin a release").
- **An empty list or the pattern `.*`.** The title check then accepts each scope.
- **A test that compares the caller with the labels file.** It reads the content of a workflow (owner decision).
