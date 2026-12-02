# Design

## Decisions
- **Set `commitMessageTopic`, not a title template.** Renovate builds the commit subject and the title from the topic. The title check reads the commit subject of a pull request with one commit, so a title-only change still fails.
- **Name the image in full and leave out `Docker tag`.** The last two parts of a Docker Hub name are the full name, so they do not shorten it. The full name keeps the namespace, and the summary fits in 60 characters.
- **Match with a positive regex.** `/^[^/.]+(\/[^/]+)?$/` matches `postgres` and `otel/opentelemetry-collector-contrib`. A first part with a dot is a registry host, so the rule of the registry host keeps that image.
- **Place the rule after the registry-host rule.** The two rules never match the same name, and the rule of the devcontainer features still comes later.
- **Test with jq.** The lookup log keeps no title, so the cases find the last rule that sets a topic for a name and check its words and the length of the summary.

## Rejected alternatives
- **Match each docker image.** The rule would replace the topic of the registry-host rule and of the feature rule.
- **Use the last part with `Docker tag`.** The example has 61 characters, over the limit.
- **Use the last part with no words.** The title loses the namespace.
