# Proposal: #414

## Why

#414, a defect list of the review of #412. #412 gave the person-only project steps to agents. Three results of that change disagree with the owner rule of 2026-12-03 and the template of dan-petty/github-workflows:

- `openspec/config.yaml` lists 4 steps that stay with a person. The template lists 7 and gives the limit of 1 retry. The file said "2 failed retries".
- `k8s/bases/valkey/README.md` replaced the approval of a change to the cluster-wide Argo CD setting `--enable-helm` with a comparison of options. The text names no command, no limit and no check of the result.
- `helm/README.md`, `tf/github/dan-petty/README.md` and the open changes 169 and 175 give 2 retries. SECURITY.md of dan-petty/devops-cli (Agent Steps) gives 1 retry, then stop.

## What Changes

- `openspec/config.yaml` equals `templates/repository/openspec/config.yaml` of dan-petty/github-workflows, except the one line "Product:" of this repository. The person list has 7 steps, the retry limit is 1, and the second agent works in a separate session.
- The Valkey README gives the steps of the `--enable-helm` change: compare 2 options, edit `helm/argo-cd/values.yaml`, merge by a person, run `devops k8s deploy-stack --stack infra` after its `--dry-run` with 1 retry, then a check by a second agent in a separate session. The approval gate of the owner is replaced by this review. A person merge still applies, because `helm/argo-cd/values.yaml` is in this repository, which is outside homelab.
- `helm/README.md`, `tf/github/dan-petty/README.md` and the tasks of the open changes 169 and 175 say "1 retry, then stop".
- `AGENTS.md` holds no list of the steps that stay with a person, so it needs no edit. The body of #412 does not claim one.
- The archive of #411 keeps its text: an archived change is history.
- The change alters no behavior that a consumer observes, so it has no spec delta.

## Impact

Only documents and comments change. No rendered manifest, value or workflow changes.

## Feasibility

Confirmed on 2026-12-04:
- `diff` of `templates/repository/openspec/config.yaml` (dan-petty/github-workflows, main after #160) and `openspec/config.yaml` showed 3 differences: the header, the "Product:" line and the rule of the tasks.
- `devops k8s deploy-stack --help` lists `--stack` and `--dry-run`. `devops argo cd applications --help` lists `list`.
- `helm/argo-cd/values.yaml` holds `configs.cm` and no `kustomize.buildOptions`.

## Existing Tool Considered

The commands `devops k8s deploy-stack` and `devops argo cd applications list` cover the Argo CD step. This change builds nothing and deletes no code.
The change fits one pull request.
