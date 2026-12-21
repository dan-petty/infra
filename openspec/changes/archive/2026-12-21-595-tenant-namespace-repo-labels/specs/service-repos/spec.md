## ADDED Requirements

### Requirement: Each tenant namespace names its repository
The chart `service-tenant` SHALL give each Namespace of a services entry, and its store namespace, the labels `roadmap.devops-cli/owner` and `roadmap.devops-cli/repo` with the last two names of the path of `repoURL`, in lower case and without `.git`. It SHALL set neither label when the path does not give two names that are both label values.

#### Scenario: A repository URL with an owner
- **WHEN** `untt charts/service-tenant` renders an entry with `repoURL` `https://git.example.com/Example-Owner/Example.Site.git`
- **THEN** each Namespace has the owner `example-owner` and the repository `example.site`

#### Scenario: A repository URL with no owner
- **WHEN** `untt charts/service-tenant` renders an entry whose `repoURL` path holds one name
- **THEN** no Namespace has a repository label
