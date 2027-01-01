# infra

Tested infrastructure templates for people who run a Kubernetes platform and want good defaults to
start from: OpenTofu modules for EKS, AKS, GKE and GitHub, Ansible roles for k3s, Kustomize bases
and Helm values. Every change is checked in CI.

Each release has a version tag, so you can pin the one you tested and move up when you're ready. I
use the templates the same way for my own k3s homelab.

Built by [Daniel Petty](https://danielpetty.com), who takes on consulting work in Kubernetes, CI/CD
and DevSecOps.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/parts-dark.png">
  <img src="docs/assets/parts-light.png" width="1200" height="630" alt="Your repository pins the templates of infra at a release tag, and the templates make a cloud or a k3s cluster and fill it">
</picture>

_Figure 1. How the parts work together. Your repository pins infra at a release tag. The OpenTofu
modules make a cloud cluster (EKS, AKS or GKE), or the Ansible roles make a k3s cluster on your own
nodes. The Helm values and the Kustomize bases set up the platform add-ons, such as Grafana and
Argo CD. The package `service-tenant`, a Helm chart, gives each of your workloads its namespaces and
limits. The dotted line is a step beside that flow: Renovate proposes the next release._

## What is in here

| Area | Templates |
| --- | --- |
| Cloud clusters (`tf/modules/`) | `aws-eks`, `azure-aks` and `gcp-gke`, each with an example |
| GitHub and Cloudflare as code (`tf/modules/`) | `github-repository` and `cloudflare-public-ingress`, each with an example |
| Observability (`helm/`) | Prometheus, Prometheus Operator CRDs, Grafana, Loki, Tempo, Pyroscope, OpenTelemetry Collector, k8s-monitoring |
| Delivery (`helm/`) | Argo CD, Argo CD Image Updater, Argo Workflows, Actions Runner Controller with its runner scale set, Renovate, Gitea |
| Platform (`helm/`) | cert-manager, External Secrets, Traefik, agentgateway, CloudNativePG with its Barman Cloud plugin, Longhorn, SeaweedFS operator, K8up, Kured, Descheduler, Trivy Operator, Mattermost operator, Sigstore policy-controller |
| GPU and AI (`helm/`) | NVIDIA device plugin, DCGM exporter, Qdrant, Open WebUI |
| Service onboarding (`charts/`, `k8s/bases/`) | The chart `service-tenant` and the base `service-repos` ([docs/service-repos.md](docs/service-repos.md)) |
| Supply chain (`charts/`) | [`signed-images`](charts/signed-images/README.md): a cluster that runs only images with proof of which workflow built them, with a test on real images |
| Kustomize (`k8s/`) | Bases such as an [agent sandbox](k8s/bases/agent-sandbox/README.md), Valkey, cloudflared, SearXNG and the Gateway API CRDs; components for network policy, admission policy and gVisor |
| Nodes (`ansible/`) | The roles `common`, `k3s_server`, `k3s_agent`, `nvidia`, `gvisor`, `cpu_tuning` and `data_disk`, and generic playbooks |

You can try a template without a cluster. Clone the repository and render one:

```sh
git clone https://github.com/dan-petty/infra.git
kustomize build infra/k8s/bases/valkey
```

To use a template, pin it at a release tag ("Pin a release").

## Which templates are here

A template belongs here when two or more projects use it, or when it's a platform part that any
service can use. A template that only one project uses stays with that project
([the decision and its reasons](https://github.com/dan-petty/devops-cli/blob/main/docs/adr/0032-infrastructure-templates-live-in-four-homes.md)).
The OpenTofu code that runs my own accounts is in a private repository. The reusable GitHub Actions
workflows and the template for a new repository are in
[dan-petty/github-workflows](https://github.com/dan-petty/github-workflows).

## infra holds no private data

This repository is public, so it holds no secrets and nothing about a real environment: no real
domain, host or node name, private address, device path, inventory or token. Templates,
tests and documents use the placeholder `<domain>`, the domain `example.com` and the RFC 5737
addresses 192.0.2.0/24, 198.51.100.0/24 and 203.0.113.0/24. You supply your own values.
A check in CI refuses real ones ("Private-data guard").

## Layout

| Folder | Content |
| --- | --- |
| `k8s/bases/` | Kustomize bases. |
| `k8s/components/` | Kustomize components, with their Prometheus rules in `rules/`. |
| `k8s/tests/` | The test overlay of each base and component. |
| `charts/` | The Helm charts that infra writes, with their test values and unit tests. |
| `helm/` | The values templates of upstream Helm charts, each with a floating test chart that CI validates against the latest upstream chart. |
| `ansible/` | The Ansible collection `dan_petty.infra`: `galaxy.yml`, `roles/`, `playbooks/` and its `tests/`. |
| `collections/` | `requirements.yml`: the collections that `ansible/` depends on, each by its git repository and release tag, for the checks. |
| `tf/modules/` | OpenTofu modules. |
| `tf/examples/` | An example for each OpenTofu module. |
| `renovate/` | Compatibility shims forwarding to the shared Renovate presets in `dan-petty/github-workflows`. |
| `docs/` | Documents that apply to more than one template. `docs/assets/parts.mmd` is the text of Figure 1 ([how to draw it again](https://github.com/dan-petty/devops-cli/blob/main/docs/DESIGN.md#make-a-picture)). |
| `.github/workflows/` | CI (`ci.yml`) and the Copier-managed callers of `dan-petty/github-workflows`: the title check (`pr-title.yml`) and the releases (`release.yml`). |

The README of each folder tells its content and the consumers of each template. Each folder that
a CI job checks has an `example` fixture, so CI proves that each check runs; the test chart of
each values template is the fixture of `helm/`.

## Pin a release

A consumer pins infra at a release tag `vX.Y.Z`, never at `main`. Renovate updates each pin.

| Form | Pin |
| --- | --- |
| Kustomize base or component | `https://github.com/dan-petty/infra//k8s/bases/<base>?ref=vX.Y.Z` |
| Argo CD source | `repoURL: https://github.com/dan-petty/infra.git` with `targetRevision: vX.Y.Z` |
| Ansible collection | `name: https://github.com/dan-petty/infra.git#/ansible/`, `type: git`, `version: vX.Y.Z` |
| OpenTofu module | `git::https://github.com/dan-petty/infra.git//tf/modules/<module>?ref=vX.Y.Z` |
| Reusable workflow | `uses: dan-petty/github-workflows/.github/workflows/<workflow>.yml@<sha> # vX.Y.Z`, a release of dan-petty/github-workflows ([its README](https://github.com/dan-petty/github-workflows#pin-a-release)) |
| Copier template | `copier copy --vcs-ref vX.Y.Z https://github.com/dan-petty/github-workflows.git <dir>`, a release of dan-petty/github-workflows ([its README](https://github.com/dan-petty/github-workflows#pin-a-release)) |

A caller of a reusable workflow pins `<sha>`, the commit of the tag (`git rev-parse vX.Y.Z^{commit}`),
with the tag in a comment: the github-actions manager of Renovate writes this form for a digest pin
(`pinDigests` of
[renovate/base.json](https://github.com/dan-petty/github-workflows/blob/main/renovate/base.json) of
dan-petty/github-workflows), and a repository with a supply-chain rule refuses a bare tag. Each pin
has one owner. The template of dan-petty/github-workflows renders
the callers `.github/workflows/pr-title.yml` and `.github/workflows/release.yml` of a
repository, and the copier update of the template moves their
pins. Renovate moves each other pin, such as the workflow callers in `ci.yml`. A release of infra
holds no reusable workflow and no repository template, so Renovate leaves legacy callers of infra
workflows alone.

## Releases

[release-please](https://github.com/googleapis/release-please-action) makes each release. On each
push to `main`, `.github/workflows/release.yml` calls the reusable workflow `release.yml` of
dan-petty/github-workflows ("Call the reusable workflows"), which opens or updates one release pull
request. It holds the next version in `version.txt`, `.release-please-manifest.json` and
`ansible/galaxy.yml`, the next tag `vX.Y.Z` in `k8s/bases/service-repos/applicationsets.yaml`, and
the new entry of `CHANGELOG.md`. The workflow turns on auto-merge and requests review (`dan-petty` by default) on the release pull request, and
GitHub merges it when its required checks pass; a person can also merge it. The next run of
release-please creates the tag `vX.Y.Z` and its GitHub release. `.github/CODEOWNERS` also names
`dan-petty` as the owner of each file, so GitHub asks dan-petty to review each pull request on
public repositories. With the repository setting *immutable releases*, nobody can move
or delete a published tag, so a pin always gets the same content.

release-please reads the type of each commit on `main` since the last release. The largest change
gives the next version. The merge settings of the repository decide if the pull request title or the
commit subjects of the branch land on `main`. Thus write the pull request title and each commit
subject as a Conventional Commit. `.github/workflows/pr-title.yml` calls the reusable workflow
`pr-title.yml` of dan-petty/github-workflows, which checks the title of each pull request into
`main`. It checks no commit subject: the merge settings give the squash commit the pull
request title (`squash_merge_commit_title` `PR_TITLE`). The scope is optional and can be
any name. The template writes the `scope/*` labels of `.github/labels.yml` from the Copier answer
`scopes`, so change them with `copier update --data scopes=<scopes>`, not in the labels file.
The next version comes from the types:

| Commit | Next version |
| --- | --- |
| The first release | `v0.1.0` (`initial-version` of `release-please-config.json`) |
| A breaking change: `!` after the type, or a `BREAKING CHANGE:` footer | The next major version. Renovate opens a major update as a separate pull request. |
| `feat` | The next minor version |
| `fix`, `perf` or `revert` | The next patch version |
| `fix(deps)` update of an image under `k8s/bases/` | The next patch version |
| `build`, `chore`, `ci`, `docs`, `refactor`, `style` or `test` | No release of its own |

A change of a template input that a consumer must follow is a breaking change.

`extra-files` of the package `.` in `release-please-config.json` lists the other files that get the
new version:

- `ansible/galaxy.yml` has the type `yaml` and the path `$.version`, so the release pull request
  writes the new version into the key `version` of the collection. This updater writes the whole
  file again with js-yaml: it removes each comment and can change the quotes of a string. Thus
  `ansible/galaxy.yml` has no comments, and each string has the quotes that js-yaml writes.
- To keep a file that names its own release tag current, put the comment `x-release-please-version`
  on that line and add `{"type": "generic", "path": "<file>"}` to `extra-files`. The release pull
  request then writes the new version on that line only. A YAML file also needs the type
  `generic`: for a path with no type, release-please also sets a key `version` of the file with the
  updater `yaml`, which removes the comments. `k8s/bases/service-repos/applicationsets.yaml` pins
  the chart `charts/service-tenant` this way, so each release tag of the base names the chart of the
  same tag. `tests/test-service-repos.sh` checks that the pin is `v` and the version of
  `version.txt`.

The release App gives the token of the job, so the checks of `ci.yml` run on the release pull
request. A pull request that `GITHUB_TOKEN` opens starts no workflow. The job runs in the
environment `release`, which holds the variable `RELEASE_APP_CLIENT_ID` and the secret
`RELEASE_APP_PRIVATE_KEY` of the App. When one of them is missing, the job stops with an error that
names it.

## Call the reusable workflows

infra calls the reusable workflows of
[dan-petty/github-workflows](https://github.com/dan-petty/github-workflows#call-the-reusable-workflows)
at the commit of a release tag, as each other repository calls them ("Pin a release"). Its README
gives the inputs, the outputs and the permissions of each workflow.

| Caller | Workflow | Check |
| --- | --- | --- |
| The job `changes` of `ci.yml` | `changes.yml`: the path filter of the check jobs | `Changes / Changes` |
| The job `private-data` of `ci.yml` | `private-data.yml`: gitleaks with the shared rules | `Private-data guard / Scan` |
| The job `k8s-validate` of `ci.yml` | `k8s-validate.yml`: the Kustomize roots, Helm charts and Prometheus rules of infra, with the judgments of `helm/.trivyignore.yaml` and per-chart `.kube-linter-exclude` files ([helm/README.md](helm/README.md)), the tests of the service-repos base and the base browser, and the renders of the public Traefik and OTLP ingest overlays | `K8s run / Validate` and `K8s run / Repository checks` |
| The job `tofu` of `ci.yml` | `opentofu.yml`: `tofu fmt`, tflint, `trivy config` and `tofu validate` of `tf/`, `trivy config` and `tofu validate` of each folder of `tf/examples/` | `OpenTofu / OpenTofu` |
| The job `ansible` of `ci.yml` | `ansible.yml`: the install of `collections/requirements.yml`, ansible-lint, the build of the collection and `tests/test-ansible-collection.sh` | `Ansible / Ansible` |
| The job `workflows` of `ci.yml` | `lint.yml`: actionlint on the workflows, shellcheck on each tracked `*.sh` file, [zizmor](https://docs.zizmor.sh/) on `.github/`, yamllint and the Renovate config validator | `Workflows / Lint` |
| The job `repository-checks` of `ci.yml` | `k8s-validate.yml`, job `Repository checks`: `tests/test-k8s-bases.sh`, `tests/test-github-repository-module.sh` and `tests/test-cloudflare-public-ingress-module.sh` | `Repository checks / Repository checks` |
| `pr-title.yml` | `pr-title.yml` | `PR title / Semantic PR title` |
| `rerun-transient.yml` | `rerun-transient.yml`: runs the failed jobs of a pull request again, one time, when each cause is temporary | No check of a pull request |
| `release.yml` | `release.yml`, in the environment `release` | `Release / Release Please` |

The zizmor step of `lint.yml` checks the workflows: each action and each reusable workflow has a pin
to a commit SHA, no job gets more permissions than it needs and no call passes `secrets: inherit`.

## Tools

The repository pins no tool and has no dev container. Each called workflow runs in the devtools
image of dan-petty/github-workflows, which holds the tools at the versions of the image tag of the
pin of the workflow ("Call the reusable workflows"). To run a check locally, use the same image:
`podman run --rm -v "$PWD":/w -w /w ghcr.io/dan-petty/devtools:<tag> <command>`. The command of the
job `K8s run` uses `yq` of the image to read the input `helm-charts` of `ci.yml`.

## Checks

`.github/workflows/ci.yml` runs on each pull request, each push to `main` and each manual run
(`workflow_dispatch`). The Private-data guard, the job `Workflows` and the job `Repository checks`
run on each of these events. Each other check job runs only when a change touches the files of its
tool. A manual run runs every check job.

The check `CI gate` needs each check job and the job `Changes`. It always reports. It fails when
one of these jobs failed or was cancelled; a skipped job passes. The ruleset `main`, which the root
`tf/github/dan-petty` of dan-petty/homelab holds, requires the status checks `CI gate` and
`PR title / Semantic PR title`. Thus add each new check job to `needs` of the job `gate`.

To run a job locally, run its command from the repository root. The job `K8s run` runs the script
`scripts/k8s-validate.sh` of dan-petty/github-workflows at the tag of the pin of `ci.yml`, so a
local run takes it from a clone of that tag next to infra:
`git clone --depth 1 --branch vX.Y.Z https://github.com/dan-petty/github-workflows.git ../github-workflows`.

| Job | Command |
| --- | --- |
| Private-data guard | `../github-workflows/scripts/private-data-scan.sh dir .` before the other commands, because it also reads their output, such as `.terraform/` and `ansible/.ansible/`. After them, `../github-workflows/scripts/private-data-scan.sh git --log-opts=origin/main..HEAD` scans the new commits only |
| K8s run | `KUSTOMIZE_ROOTS="$(ls -d k8s/tests/*/)" HELM_CHARTS="$(yq -r '.jobs["k8s-validate"].with["helm-charts"]' .github/workflows/ci.yml)" PROMTOOL_RULES=k8s/components/example/rules/example.rules.yaml TRIVY_IGNORE_FILE=helm/.trivyignore.yaml ../github-workflows/scripts/k8s-validate.sh all`, then `tests/test-service-repos.sh`, `tests/test-browser-base.sh`, `tests/test-traefik-values.sh`, `tests/test-otel-ingest-values.sh`, `tests/test-agentgateway-bases.sh` and `tests/test-signed-images-chart.sh` |
| OpenTofu | `tofu fmt -check -recursive tf/`, `tflint --recursive --config "$PWD/.tflint.hcl"`, in each folder of `tf/examples/`: `trivy config --exit-code 1 --severity HIGH,CRITICAL --ignorefile tf/.trivyignore.yaml --skip-dirs '**/.terraform' --tf-vars <folder>/<name>.tfvars.example <folder>` (with no `--tf-vars` for a folder that has no such file; a bare `trivy config tf/` gets no variable values and reports GCP-0061), then `tofu init -backend=false` and `tofu validate` |
| Ansible | `ansible-galaxy collection install -r collections/requirements.yml`, `ansible-lint` and `ansible-galaxy collection build` in `ansible/`, and `tests/test-ansible-collection.sh` |
| Workflows / Lint | `actionlint`, `git ls-files -z '*.sh' \| xargs -0 -r shellcheck`, `zizmor --offline .github/` and `git ls-files -z '*.yaml' '*.yml' \| xargs -0 -r yamllint --strict` |
| Agent sandbox | `tests/test-agent-sandbox.sh`, which starts a k3s cluster with gVisor in Docker and deletes it |
| Signed images | `tests/test-signed-images.sh`, which starts a k3s cluster in Docker and deletes it |
| Repository checks | `tests/test-k8s-bases.sh`, `tests/test-github-repository-module.sh` and `tests/test-cloudflare-public-ingress-module.sh` |

## Private-data guard

The workflow `private-data.yml` of dan-petty/github-workflows runs gitleaks with the shared rules:
the default rules of gitleaks for secrets, and rules for private addresses, for names of a local
network, and for device paths. infra adds no rule and no exception. The
[README of github-workflows](https://github.com/dan-petty/github-workflows#private-data-guard)
describes the rules, and its tests hold a case for each one.

The guard also refuses each domain of the Actions secret `PRIVATE_DOMAINS` (one domain on each line)
and each subdomain of it, so no file holds a real domain. When the secret is not set, the job writes
a warning in its log and its summary, and runs the other rules.

## Pre-commit hooks

Run `pre-commit install` once in each clone. The hooks of `.pre-commit-config.yaml` refuse a commit
on `main`, check the syntax and the format of the files, and run the private-data guard on the staged
changes.

## License

[MIT](LICENSE).
