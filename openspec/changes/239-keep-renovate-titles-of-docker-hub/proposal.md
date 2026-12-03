# Proposal

## Why

The title check allows a summary of at most 60 characters, and Renovate writes `update otel/opentelemetry-collector-contrib Docker tag to v0.166.0` for a Docker Hub image, a summary of 66 characters. The check then fails on each such pull request and automerge stops (#239).

## What Changes

- Add one package rule to `renovate/base.json` after the registry-host rule: `matchDatasources: ["docker"]`, `matchPackageNames: ["/^[^/.]+(\\/[^/]+)?$/"]` and `commitMessageTopic: "{{{depName}}}"`, so an image reference with no registry host gets the topic of its full name with no `Docker tag` and no `Docker digest` words.
- Add four jq cases to `tests/test-renovate-presets.sh` that read the last docker topic rule that matches a name: the topic of `otel/opentelemetry-collector-contrib` is `{{{depName}}}`, its summary at `v0.166.0` is at most 60 characters, the Docker Hub rule does not match `ghcr.io/cloudnative-pg/postgresql`, and the registry-host topic keeps `Docker tag`.
- Describe the Docker Hub rule in `renovate/README.md`, next to the rule of the registry-host image.
- Rename the requirement `The title of an image update names the image in short form` of the capability `renovate-titles` to `The title of an image update names the image in a form within 60 characters`, because the new text names a Docker Hub image by its full name and no longer states a short form for it.
- Change the text of that requirement so that it covers an image reference with no registry host, and keep its two scenarios `A long image reference` and `The preset stays valid`.
- The change fits one pull request.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `renovate-titles`: The title of an image update names the image in a form within 60 characters

## Impact

- Code: `renovate/base.json`
- Documents: `renovate/README.md`
- Tests: `tests/test-renovate-presets.sh`

## Feasibility

- Probe: "The path `renovate/base.json` is a file of the staging commit.", "The path `renovate/README.md` is a file of the staging commit." and "The path `tests/test-renovate-presets.sh` is a file of the staging commit." — the three files that the change edits exist at the staged commit.
- Probe: "The path `base.json` is no file at the root of the staging commit. These files of the commit are candidates: `renovate/base.json`. No commit in the history deleted or renamed it." — the preset of the issue is the file `renovate/base.json`, not a file of the root.
- Probe: "The path `resources/docker-compose/docker-compose.yml` is no file of the staging commit. No commit in the history deleted or renamed it." — that path belongs to the consumer repository dan-petty/vibes, which the issue cites as its example, so this change edits no path of it and compensates for nothing.
- `read_file` of `renovate/base.json` lines 130 to 155 showed the registry-host rule with the topic `renovate/base.json:139:"commitMessageTopic": "{{{replace '^(.*/)?([^/]+/[^/]+)$' '$2' depName}}} {{#if (equals updateType 'digest')}}Docker digest{{else}}Docker tag{{/if}}"`, so that rule names an image with a registry host by the last two parts of its reference plus the `Docker tag` or `Docker digest` word.
- `read_file` of `renovate/base.json` lines 130 to 155 showed the action rule at `renovate/base.json:145:"commitMessageTopic": "{{{depName}}}"` and the devcontainer feature rule at `renovate/base.json:151:"commitMessageTopic": "feature {{{replace '^.+/' '' depName}}}"`, so the new rule goes between line 140 and line 141 and replaces neither.
- `read_file` of `tests/test-renovate-presets.sh` lines 104 to 135 showed the helper `topic_case` and its calls at `tests/test-renovate-presets.sh:127:topic_case infra` and `tests/test-renovate-presets.sh:128:topic_case github-workflows`, and the rule that picks a topic at `tests/test-renovate-presets.sh:119:and ($rules[$matches | max].commitMessageTopic | startswith($repo)))`, so the last rule that sets a topic and matches a name gives the topic, and the new Docker Hub rule comes before the topic rules of infra and of dan-petty/github-workflows.
- `read_file` of `tests/test-renovate-presets.sh` lines 104 to 135 showed that each case increments `cases`, prints `ok` or `FAIL` and increments `failures`, so the new cases assert the topic of the preset with jq and run offline.
- `read_file` of `renovate/README.md` lines 20 to 36 showed `renovate/README.md:25:The title check allows a summary of at most 60 characters` and `renovate/README.md:27:A container image with a registry host is named by the last two parts of its`, the bound and the sentence that the new sentence follows.
- `read_file` of `README.md` lines 88 to 96 showed `README.md:92:subject of the commit of a pull request with one commit`, so the title check reads the commit subject too, and the fix belongs in the commit message topic that sets the subject and the title together.
- `read_file` of `README.md` lines 180 to 188 showed `README.md:184:| Renovate presets |` and `read_file` of `.github/workflows/ci.yml` lines 515 to 530 showed `.github/workflows/ci.yml:524:run: mise exec -- tests/test-renovate-presets.sh`, so the check of the presets is that script in the CI job Renovate presets.
- `read_file` of `tests/test-renovate-presets.sh` lines 28 to 40 showed `tests/test-renovate-presets.sh:34:RENOVATE_VERSION=45.3.2`, the pinned release that the script installs with `npx`; the change keeps that value and adds no constant.
- `read_spec` of `renovate-titles` returned the purpose "The titles that the shared Renovate preset `renovate/base.json` gives the update pull requests, so that they pass the title check." and exactly three requirement names, the first of them `The title of an image update names the image in short form`, so the delta modifies an existing requirement and adds no requirement name.
- `read_spec` of `The title of an image update names the image in short form` returned its text and its two scenarios `A long image reference` and `The preset stays valid`, so the delta holds both and no other scenario is available to it.
- The review finding: the new text says `It SHALL name an image of Docker Hub by its full image name, with no `Docker tag` and no `Docker digest` words`, which contradicts the base name `short form` for that case. The delta therefore carries a `renamed` entry from `The title of an image update names the image in short form` to `The title of an image update names the image in a form within 60 characters`, and the `modified` entry takes the new name, because the archive renames before it modifies. The new name is no name of the capability, as the three names that `read_spec` lists show.
- The check refused the earlier plan with "Scenario 'A long Docker Hub image name' of requirement 'The title of an image update names the image in short form' has no behavior task." and the same for 'An image with a registry host'. A new scenario needs a behavior group whose `test` names it, and this repository has no Python package to hold one: `list_files` of the root returned 31 entries and none is `src`. So the delta adds no scenario, and the Docker Hub rule is stated in the text of the renamed requirement, whose two scenarios the base spec already holds and which are therefore exempt.
- `list_files` of the repository root returned 31 entries, and none of them is `src`, so no `behavior` group can change a Python file here and no behavior test can name the script `tests/test-renovate-presets.sh`.
- The character counts: `update otel/opentelemetry-collector-contrib Docker tag to v0.166.0` has 66 characters, `update otel/opentelemetry-collector-contrib to v0.166.0` has 55, and `update opentelemetry-collector-contrib Docker tag to v0.166.0` has 61; the check counts the summary after the prefix `chore(deps): `, not the prefix.
- First checks of the implementation against the real system: `mise install --locked`, then `mise exec -- tests/test-renovate-presets.sh`, which runs `renovate-config-validator --strict` on `renovate/base.json`, `renovate/k8s.json` and `.github/renovate.json` and then the jq cases; the two new topic cases fail before the rule and pass after it.
- Runner capabilities: `bash`, `jq`, `npm`, `node` and `git` are runner tools of the image, and `mise` is `NOT_IN_RUNNER`, so each group gives a `process` that an agent runs on a host that has `mise`, and the pod has a read-only root and no cluster token.
- Failure class of the script: a jq filter that exits non-zero or prints false makes its case print `FAIL` and the script exit 1 with a count of the passed cases; the four new jq cases read a local JSON file, so they double no process and reach no network, no cluster and no real scanner.
- Network precondition of the script that the process runs: `npx --yes --package renovate@45.3.2` needs a network to the npm registry, and the lookup part needs a network to the GitHub API and a client of GitHub with a token in `RENOVATE_GITHUB_COM_TOKEN`; the plan calls no function of its own that needs a checkout, a client or a network.

## Existing Tool Considered

renovatebot/renovate (AGPL-3.0, maintained, last activity 2026-11-28) builds the commit subject and the pull request title from `commitMessageTopic`, and the project already extends this preset; the change adds one package rule and builds no code, so it has no build cost.

## Dependencies

None.
