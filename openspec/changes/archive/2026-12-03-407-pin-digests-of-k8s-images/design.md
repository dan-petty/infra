# Design

## Decisions

- **One package rule for the three managers.** The managers share the setting, so one rule with a list of managers is the smallest form. The `description` of the rule records why, as each rule of the preset does.
- **The test runs the pattern and does not read `pinDigests`.** The header of `tests/test-renovate-presets.sh` says that no case compares a setting to its value. A case that runs the pattern on three lines tests what the pattern does. The setting `pinDigests` has the proof of the validator and of the lookup dry run in the spec.
- **The digest group is optional and holds `sha256:` and 64 hex digits.** It matches the form that Renovate writes, and an image with no digest still matches.

## Rejected alternatives

- **A jq case that asserts `pinDigests` is `true`.** It compares a setting to its value, which the file forbids.
- **Two pull requests, one for each issue.** Both edit `renovate/k8s.json` and `renovate/README.md`, and a second pull request on the same files waits on the first.
- **Set `pinDigests` for the custom manager too.** The custom manager reads one CloudNativePG field, and dan-petty/homelab#838 asks only that it reads the digest.
