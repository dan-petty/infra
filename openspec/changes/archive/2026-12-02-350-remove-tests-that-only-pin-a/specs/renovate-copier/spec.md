## MODIFIED Requirements

### Requirement: The copier update has one branch with the newest release
The shared Renovate presets SHALL give the copier manager `separateMajorMinor: false`, `separateMinorPatch: false`, and the weekly schedule `* * * * 1`, so that each repository gets at most one weekly copier update to the newest release of the template without opening a second pull request on every mid-week workflow release.

#### Scenario: The preset joins the update types of the copier update
- **WHEN** the template of `dan-petty/github-workflows` has a major, a minor and a patch release in one week
- **THEN** Renovate opens one copier pull request on Monday for the newest release

### Requirement: Non-template callers of dan-petty/github-workflows stay on one branch
The shared Renovate presets SHALL set `separateMinorPatch: false` for `github-actions` on `dan-petty/github-workflows`, so that minor and patch updates of workflow callers stay in one pull request.

#### Scenario: The preset keeps workflow callers on one branch
- **WHEN** `dan-petty/github-workflows` has a minor and a patch release
- **THEN** Renovate moves the pin of each caller that the template does not render in one pull request
