# Proposal: open an update as soon as it is released

## Why
`renovate/base.json` set the schedule `* * * * 1` (each Monday, UTC), `prHourlyLimit: 2` and
`prConcurrentLimit: 8` for all repositories (#317). So Renovate opened a minor or major update only
on a Monday, and a Monday run could open at most 2 pull requests in one hour. The owner's
direction is to let package management tools work as expected and to remove tooling that blocks
updates and upgrades. On 2026-12-01 the owner approved the removal of the Monday schedule, so that
updates open as soon as they are released.

## What Changes
- `renovate/base.json` sets no `schedule`, no `prHourlyLimit` and no `prConcurrentLimit`, so the
  Renovate defaults apply: `at any time`, 2 an hour and 10 open.
- `renovate/base.json` sets no `schedule` for `lockFileMaintenance`, so Renovate uses its default
  `before 4am on monday`. Before, the window was the whole Monday.
- The package rule of the `patch` update type with the schedule `at any time` is gone: it sets the
  default and has no effect.
- The rule of the images that publish several tags a day (`ghcr.io/renovatebot/renovate`,
  `renovatebot/renovate`, `searxng/searxng`, `docker.io/searxng/searxng`) keeps the weekly schedule.
- `renovate/README.md` and the descriptions in `renovate/base.json` and `.github/renovate.json` state
  the behavior ("Schedule and limits").
- The limit of 4 concurrent pull requests of `vulnerabilityAlerts` stays: the issue names two limits
  and this is a third.
- A rule of a repository that sets `schedule: at any time` is redundant after the merge. This change
  edits no other repository (follow-up).

## Capabilities
- `renovate-schedule` (new).

## Impact
- Each consumer reads the preset from `main`, so the change applies to each consumer from the
  merge. The first Renovate run after the merge opens the updates that waited for Monday.
- The default `prHourlyLimit` of 2 paces the opening: at most 2 new pull requests an hour in a
  repository.
- Load, from the Dependency Dashboard of each repository on 2026-12-01, without the lock file
  maintenance branch and without an update that waits for an approval. Open is the number of open
  Renovate pull requests, Waiting is the number of updates that wait for the Monday schedule, and
  Limited is the number of updates that wait for a limit:

  | Repository | Open | Waiting | Limited | Open and queued |
  | --- | --- | --- | --- | --- |
  | infra | 2 | 0 | 10 | 12 |
  | homelab (private) | 2 | 0 | 10 | 12 |
  | devops-cli | 2 | 0 | 6 | 8 |
  | danielpetty.com (public) | 2 | 1 | 3 | 6 |
  | devtools | 2 | 2 | 0 | 4 |
  | github-workflows | 1 | 6 | 0 | 7 |
  | vibes, dreamscaper, dotfiles, devcontainer-features | 0 | 2 each | 0 | 2 each |

  devtools also shows 8 CVEs with a Renovate fix. A vulnerability alert has no schedule, so the
  change does not move them. Two of the 6 waiting updates of github-workflows are releases of the
  `renovate` npm package, which stay weekly.
- The limit of 10 open pull requests binds in infra and homelab only (12 open and queued). With
  the former 8 it bound in the same two repositories, and 4 updates waited. The limit of 2 an hour
  opens the 10 queued updates of infra and homelab in 5 hours.
- Cost in the private repository homelab: #318 measured about 50 billed runner minutes a
  day for each open pull request there, because each rebase runs the checks again. A full queue of
  10 open pull requests is about 500 minutes a day, against 8 open pull requests, about 400
  minutes. The default 10 adds at most 2 open pull requests, so at most 100 minutes a day.
- Renovate rebases and merges each open pull request on any day (#318), so a major update or a k3s
  update of homelab can merge on any day. The approval rules for Python, Node, Mattermost and the
  data services still hold such an update on the Dependency Dashboard.
- Lock file maintenance opens in the window `before 4am on monday` UTC, not the whole Monday. A
  Renovate run in the hours 0 to 3 UTC of a Monday opens it. Renovate runs each 2 hours (#318), so
  the window holds 2 runs.
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-01 with the Renovate 45.6.4 documentation and source
(`lib/config/options/index.ts` at the tag 45.6.4):
- `schedule` defaults to `["at any time"]`.
- `prHourlyLimit` defaults to `2`, the value that `base.json` set, so the line had no effect.
- `prConcurrentLimit` defaults to `10`, and `base.json` set `8`.
- `lockFileMaintenance` defaults to `enabled: false` with `schedule: ["before 4am on monday"]`, and
  the option merges with the config of the repository. `base.json` enabled it and changed the
  schedule to the whole Monday.
- `vulnerabilityAlerts` defaults to `schedule: []` and `prConcurrentLimit: 0`, so a vulnerability
  alert has no schedule and no limit unless the config sets one. `base.json` sets the limit 4.
- `config:recommended` extends `:dependencyDashboard`, `:semanticPrefixFixDepsChoreOthers`,
  `:ignoreModulesAndTests`, `group:monorepos`, `group:recommended`,
  `mergeConfidence:age-confidence-badges`, `replacements:all`, `workarounds:all`, `security:php2shell`
  and some `helpers:` presets. It sets no schedule and no limit. `:maintainLockFilesWeekly` is
  in `config:best-practices`, not in `config:recommended`.
- The other repositories keep their own settings. From their configs on 2026-12-01: no repository
  sets `prHourlyLimit` or `prConcurrentLimit`. devops-cli (the OpenSpec rule) and homelab (the
  devops-cli group) each set `schedule: at any time` in a package rule, which is redundant after
  this change. infra and github-workflows set the weekly schedule for the `renovate` npm package,
  the same purpose as the weekly rule of the preset, so they stay. vibes sets `rebaseWhen:
  behind-base-branch`, which is the default of #318 and is also redundant, but is not a schedule.
  The template `templates/repository/.github/renovate.json` of github-workflows sets only
  `extends`.
- `renovate-config-validator --strict` and `tests/test-renovate-presets.sh` pass with the new
  `base.json`.

## Existing Tool Considered
Renovate: its default values do the work. The change removes lines, builds nothing and deletes no
internal code. It deletes four settings and one package rule of `renovate/base.json`.
