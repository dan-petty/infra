## REMOVED Requirements

### Requirement: infra declares the scopes of its own titles
**Reason**: `.github/workflows/pr-title-caller.yml` does not exist in infra (#477). `.github/workflows/pr-title.yml` calls a workflow that has no input `scopes` and accepts each scope.
**Migration**: None. The template of dan-petty/github-workflows renders the `scope/*` labels.
