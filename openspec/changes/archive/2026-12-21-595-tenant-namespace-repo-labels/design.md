# Design

## Decisions

Derive the labels from `repoURL`: the last two names of its path, in lower case, without `.git`.
`repoURL` is the only source of the AppProject of the service, so it names the repository of each workload.

## Rejected alternatives

- The chart values `owner` and `repo`: each services entry would hold the repository twice, and the two
  could differ.
- A hashed value for a name that is no label value, as devops-cli writes it: no services entry has such a name.
