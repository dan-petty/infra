# Design

## Decisions
- Remove `schedule`, `prHourlyLimit` and `prConcurrentLimit` from `renovate/base.json`. A repository
  that needs a limit or a schedule sets it in its own `renovate.json`.
- Remove `lockFileMaintenance.schedule`, so the Renovate default `before 4am on monday` applies. The
  issue says to let the defaults apply, and a default is not a block on an update. The window is
  smaller than the whole Monday, and a run of Renovate every 2 hours has 2 runs in it.
- Keep `lockFileMaintenance.enabled: true`: the Renovate default is `false`, and a lock file
  refresh is wanted.
- Keep the weekly rule of the images that publish several tags a day. The `patch` rule with
  `at any time` came before it in the file, so the weekly rule won for a patch of these images
  already, and the removal of the `patch` rule changes nothing for them.
- A group branch takes the schedule of its first update (`generateBranchConfig`, Renovate 45.6.4:
  `config = { ...config, ...config.upgrades[0] }`, then `isScheduledNow(config, 'schedule')` in the
  branch worker). So the weekly rule of the images holds in a branch that starts with one of them,
  and the images of the group container images may open with the other images on any day. Before the
  change the global Monday schedule hid this. The change keeps the rule as the issue says, and builds
  no group split for it.
- Prove the change with `jq -e` on `base.json`, the strict validator and `tests/test-renovate-presets.sh`.

## Rejected alternatives
- Keep `prConcurrentLimit: 8`. The queue holds 12 open and queued updates in infra and homelab, and
  8 against 10 holds back 2 more pull requests. The hourly limit of 2 already paces the opening,
  and 2 open pull requests of homelab cost about 100 billed minutes a day (50 for each). This does not
  justify a setting that differs from the default and blocks updates.
- Keep `prHourlyLimit: 2`. It equals the default, so it has no effect.
- Keep the `patch` rule with `at any time`. It sets the default schedule, so it has no effect.
- Keep `lockFileMaintenance.schedule` at the whole Monday. It differs from the default and the issue
  gives no reason for it. The change to the default is easy to undo if a run misses the window.
- Remove `vulnerabilityAlerts.prConcurrentLimit`. The issue names two limits and this is a third:
  devtools shows 8 CVEs with a fix and the limit holds 4 at a time. It needs its own decision of
  the owner (follow-up).
- Add a test that reads the values of `base.json`. The rules of this repository ask for a validator
  command or a live check as proof of a config scenario, and the strict validator is already in the
  test.
