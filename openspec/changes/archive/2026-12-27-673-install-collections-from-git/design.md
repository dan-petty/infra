# Design: #673

## Decisions

- Each entry names the release tag, as in dan-petty/homelab#2431. The ansible-galaxy manager of Renovate reads
  the version of a git entry as a tag and has no digest support, so it would not update a commit SHA.
- The file is outside `ansible/`, so the build of the collection does not hold it.
- `ansible/galaxy.yml` and the file move in one pull request of Renovate. When `galaxy.yml` asks for a newer
  version than the installed one, `ansible-lint` takes it from Ansible Galaxy, and the fault is back.
- `offline: false` stays in `ansible/.ansible-lint`, because `offline: true` also stops the install of the
  collection of infra itself, which the syntax check needs.

## Rejected alternatives

- A retry of the job: the outage lasted for hours.
- Git URLs as the keys of `dependencies` in `ansible/galaxy.yml`: each consumer would get them too, and a
  version range does not work with a git source.
- The collections in the devtools image: each new version would need a release of the image first.
