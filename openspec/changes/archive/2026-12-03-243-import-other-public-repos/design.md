# Design

## Decisions

- **Add the key `release_policy_id`.**: The import ID of a branch policy is `<repository>:<environment>:<id>`, and GitHub assigns the ID. The entry holds the ID, as it holds `ruleset_id`, and the module call drops it.
- **Fail the plan for a release with no policy ID.**: A null import ID fails only at the plan of the owner. A precondition on the output `imports` fails the offline test first.
- **Import the environment, the branch policy and the variable of each entry with a `release`.**: The module creates these three resources only when `release` is set. Without the imports, the first apply would try to create resources that exist.
- **Write the client ID of the release App in the entry.**: The variable `RELEASE_APP_CLIENT_ID` holds a client ID, which is a public identifier and not a secret. The module needs the value, or the plan changes the variable.
- **Write `vulnerability_alerts: false` for `github-workflows`.**: A read with a token shows that the repository has the alerts off. The entry holds the live value, so the first apply changes no setting. The owner can turn the alerts on later with one line.
- **Keep `danielpetty.com` in the file.**: Its one remaining change is tracked in #382. The README says so, and the owner decides before the first apply.
- **Put `devops-cli` last.**: The issue asks for it.

## Rejected alternatives

- **Drop `danielpetty.com` until #382 is settled.**: The repository would stay outside ADR 0041, and the entry shows the one known change.
- **A key `release_ids` map in the entry.**: One key is enough, because the environment name and the variable name are fixed.
- **Wait for the owner to move `code_quality` before the pull request.**: The move is a step of the owner, and the entries do not depend on it.
