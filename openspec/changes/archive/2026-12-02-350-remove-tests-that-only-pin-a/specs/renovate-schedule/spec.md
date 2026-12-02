## MODIFIED Requirements

### Requirement: Multi-manager tools share one group per tool
`renovate/base.json` SHALL group multi-manager pins of `uv`, `ruff`, `rumdl`, and `actionlint` after the ecosystem groups so that every pin of a release update moves in one pull request.

#### Scenario: The preset groups multi-manager tools
- **WHEN** a release of `uv`, `ruff`, `rumdl` or `actionlint` changes the pins of more than one manager
- **THEN** Renovate puts the pins of the tool in one group, and the group of the container images does not take them
