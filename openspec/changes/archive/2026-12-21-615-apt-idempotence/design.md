# Design

## Decisions

- Pin the key by checksum, as the role `gvisor` pins its repository key.
- Set `changed_when: false` on a task that only refreshes the apt cache: the refresh changes no configuration. The refresh itself stays, and its failure still fails the play.

## Rejected alternatives

- `cache_valid_time` on the refresh after the NVIDIA repositories: the role `common` can refresh the cache a moment before, so a new host would not read the new repositories.
- Run that refresh only when a source task changed: a run that fails between the source task and the refresh would leave the cache old.
- Keep the key file in the role, as `gvisor` does: it removes the variable `nvidia_container_toolkit_repo_gpg` from use, which is a change of the interface.
