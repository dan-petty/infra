## MODIFIED Requirements

### Requirement: An image that publishes several tags a day stays weekly
`renovate/base.json` SHALL keep a package rule with the schedule `* * * * 1` for the Renovate images and the SearXNG images, so that an update of them, a patch too, opens on Monday in a branch that starts with one of them (a group branch takes the schedule of its first update).

#### Scenario: The weekly rule names the images
- **WHEN** the command `jq -e '[.packageRules[] | select(.schedule == ["* * * * 1"]) | (.matchPackageNames // [])[]] | index("ghcr.io/renovatebot/renovate") != null and index("searxng/searxng") != null' renovate/base.json` runs
- **THEN** it exits 0

## ADDED Requirements

### Requirement: Multi-manager tools share one group per tool
`renovate/base.json` SHALL group multi-manager pins of `uv`, `ruff`, `rumdl`, and `actionlint` after the ecosystem groups so that every pin of a release update moves in one pull request.

#### Scenario: The preset groups multi-manager tools
- **WHEN** `tests/test-renovate-presets.sh` runs
- **THEN** the case passes that `uv`, `ruff`, `rumdl`, and `actionlint` each share one group placed after `container images`
