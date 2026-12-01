# Tasks

## 1. The preset keeps the Renovate defaults of the schedule and the limits

Kind: other.

- [x] 1.1 Remove `schedule`, `prHourlyLimit`, `prConcurrentLimit`, `lockFileMaintenance.schedule` and the `patch` rule with `at any time` from `renovate/base.json`
  - Verification: `$ jq -e 'has("schedule") or has("prHourlyLimit") or has("prConcurrentLimit") or (.lockFileMaintenance | has("schedule")) | not' renovate/base.json` exits 0
  - Verification: `$ jq -e '[.packageRules[] | select(.schedule == ["at any time"])] | length == 0' renovate/base.json` exits 0
- [x] 1.2 Keep the weekly rule of the images that publish several tags a day
  - Verification: `$ jq -e '[.packageRules[] | select(.schedule == ["* * * * 1"]) | .matchPackageNames[]] | index("ghcr.io/renovatebot/renovate") != null and index("searxng/searxng") != null' renovate/base.json` exits 0
- [x] 1.3 State the behavior in `renovate/README.md` ("Schedule and limits") and fix the descriptions of `renovate/base.json` and `.github/renovate.json`
  - Verification: `$ mise exec -- tests/test-renovate-presets.sh` exits 0

## Workflow follow-up

- Follow-up, issue not yet filed: remove the redundant `schedule: at any time` of the OpenSpec rule in dan-petty/devops-cli and of the devops-cli group in dan-petty/homelab, and `rebaseWhen: behind-base-branch` in dan-petty/vibes.
- Follow-up, issue not yet filed: the owner decides whether `vulnerabilityAlerts.prConcurrentLimit: 4` stays.
- Pending a person or an agent: after the merge, see Renovate open a minor update on a day that is not Monday (the Dependency Dashboard of dan-petty/dotfiles or dan-petty/vibes, or the log of the Renovate run).
