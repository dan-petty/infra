# Proposal: #239

## Why
The preset `renovate/base.json` shortens the title of an image update only for an image with a registry host (#239). An image of Docker Hub keeps its full name and the words `Docker tag`. For `otel/opentelemetry-collector-contrib` the summary has 66 characters, so the check `PR title / Semantic PR title` fails on each such pull request of a consumer. A shorter pull request title alone does not help: the check also reads the commit message of a pull request with one commit, and the topic sets the commit subject and the title together.

## What Changes
- Add one package rule to `renovate/base.json`. It matches the docker datasource and a name with no host (`/^[^/.]+(\/[^/]+)?$/`), and it sets the topic `{{{depName}}}`.
- Add two cases to `tests/test-renovate-presets.sh`: the topic of a Docker Hub image, and the topic of a registry-host image.
- Describe the rule in `renovate/README.md`.

## Capabilities
- `renovate-titles`: modified.

## Impact
A consumer gets the new title after it moves its pin of the preset to a release that holds the rule. A Docker Hub title loses the words `Docker tag`. Titles of an image with a registry host, of an action and of a feature do not change.

## Feasibility
The premise was confirmed with the files. In `renovate/base.json` only the rule of the registry host sets a topic for a docker image. A pull request of the same preset, `chore(deps): update searxng/searxng Docker tag to v2026.12.1-6438ff578`, shows the default topic of a Docker Hub image. The summary `update otel/opentelemetry-collector-contrib to v0.166.0` has 57 characters. The lookup run of the test cannot prove a title: its log keeps no title, so the cases read the rules with jq. Before the rule, the new case fails with no topic for a Docker Hub name. After it, `tests/test-renovate-presets.sh` passes 8 of 8 cases.

## Existing Tool Considered
renovatebot/renovate (AGPL-3.0, maintained) is the tool in use. `packageRules` with `matchDatasources` and `commitMessageTopic` cover the need, so no code is built. The change deletes no internal code.
