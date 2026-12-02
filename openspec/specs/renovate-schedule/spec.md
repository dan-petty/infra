# renovate-schedule Specification

## Purpose

How the shared Renovate preset `renovate/base.json` sets the times and the limits of the update pull requests, so that Renovate opens an update when it is released and package management works as the Renovate defaults say.

## Requirements

### Requirement: An update opens when it is released
`renovate/base.json` SHALL set no `schedule`, no `prHourlyLimit` and no `prConcurrentLimit`, and no `schedule` of `lockFileMaintenance`, so that the Renovate defaults apply: a pull request of any update type opens at any time, with at most 2 new pull requests in an hour and 10 open, and lock file maintenance opens before 4am on Monday.

#### Scenario: The preset sets no schedule and no limit
- **WHEN** the command `jq -e 'has("schedule") or has("prHourlyLimit") or has("prConcurrentLimit") or (.lockFileMaintenance | has("schedule")) | not' renovate/base.json` runs
- **THEN** it exits 0

#### Scenario: No rule repeats the default schedule
- **WHEN** the command `jq -e '[.packageRules[] | select(.schedule == ["at any time"])] | length == 0' renovate/base.json` runs
- **THEN** it exits 0

#### Scenario: A minor update opens on a day that is not Monday
- **WHEN** a repository extends `renovate/base.json` and Renovate finds a minor update on a Wednesday
- **THEN** a Renovate run opens its pull request on that day, subject to the limits of the Renovate defaults

### Requirement: An image that publishes several tags a day stays weekly
`renovate/base.json` SHALL keep a package rule with the schedule `* * * * 1` for the Renovate images and the SearXNG images, so that an update of them, a patch too, opens on Monday in a branch that starts with one of them (a group branch takes the schedule of its first update).

#### Scenario: The weekly rule names the images
- **WHEN** the command `jq -e '[.packageRules[] | select(.schedule == ["* * * * 1"]) | (.matchPackageNames // [])[]] | index("ghcr.io/renovatebot/renovate") != null and index("searxng/searxng") != null' renovate/base.json` runs
- **THEN** it exits 0

### Requirement: Multi-manager tools share one group per tool
`renovate/base.json` SHALL group multi-manager pins of `uv`, `ruff`, `rumdl`, and `actionlint` after the ecosystem groups so that every pin of a release update moves in one pull request.

#### Scenario: The preset groups multi-manager tools
- **WHEN** a release of `uv`, `ruff`, `rumdl` or `actionlint` changes the pins of more than one manager
- **THEN** Renovate puts the pins of the tool in one group, and the group of the container images does not take them
