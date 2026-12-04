# Design

## Decisions
- **Copy the template, keep one line.** The line "Product:" holds a fact of this repository, so it stays. Every other line equals the template.
- **Name `devops k8s deploy-stack` for the Argo CD flag.** The values file of `helm/argo-cd/` reaches the cluster through it, with a `--dry-run` form to read first. The second agent reads `argocd-cm` with `kubectl get`, which makes no change.
- **Keep the person merge.** The flag is a cluster-wide setting in a file of this repository. A merge outside homelab stays with a person (SECURITY.md, Agent Steps).

## Rejected
- **Turn the flag on from the cluster with `kubectl patch`.** Rejected: a live config change goes through git, and the next sync of the Application reverts a patch.
- **Edit the archive of #411.** Rejected: archive is history and the next archive run refuses a changed folder.
