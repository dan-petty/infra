# Proposal: #673

## Why

The required check `CI gate` fails while Ansible Galaxy is down (#673). `ansible-lint` installs the
dependencies of `ansible/galaxy.yml` from `https://galaxy.ansible.com`, which answered HTTP 503 for more than
eight hours on 2026-12-27. In that time, no pull request that touches `ansible/**` or `ci.yml` can pass.

## What Changes

- `collections/requirements.yml` names the three dependencies of `ansible/galaxy.yml` and the one dependency
  of those, each by its git repository and release tag.
- The job `ansible` of `ci.yml` passes the file as the input `requirements-file` of the shared workflow, which
  installs it before `ansible-lint` runs. The filter of the job reads the file too.
- `.github/renovate.json` gives the lookup of each entry the name `<owner>/<repository>`, and moves the file
  and `ansible/galaxy.yml` in one pull request.
- `README.md` and `ansible/README.md` name the file and the install.

The change has no spec delta: it alters a check of infra, and no consumer observes it.

## Capabilities

None.

## Impact

- The checks need github.com, which each job reads already.
- The install takes about 15 s and 36 MB.
- `ansible/galaxy.yml` stays the same, so a consumer still gets the same dependencies.
- The change fits one pull request.

## Feasibility

Each result is of 2026-12-27, with ansible-core 2.22.1 and ansible-lint 26.11.1, while Ansible Galaxy answered
503:

- With an empty home, `ansible-lint` in `ansible/` stops with `HTTP Code: 503`, as the job does.
- The file installs four collections into an empty home with `--server http://192.0.2.1:9/`, an address that
  does not answer.
- With that home, `ansible-lint` passes with the profile `production`, and
  `tests/test-ansible-collection.sh` passes 54 of 54 cases.
- `ansible-compat` calls `ansible-galaxy collection install <name>:<range>` for each dependency of
  `galaxy.yml`. The command asks no server when an installed version satisfies the range.
- Renovate of dan-petty/homelab reads the same four entries with the same package rule, and its dashboard shows
  no problem.

## Existing Tool Considered

`ansible-galaxy` installs a collection from a git repository (`type: git`), the shared workflow `ansible.yml`
has the input `requirements-file`, and the ansible-galaxy manager of Renovate reads such an entry. The change
adds no code.
