## Purpose

The commit type that a Renovate update of infra carries, so that a release of infra holds the new pin, and the table of `README.md` that says which dependency commit releases.

## ADDED Requirements

### Requirement: The k8s preset gives a base image update the fix prefix

`renovate/k8s.json` SHALL set `commitMessagePrefix` to `fix(deps):` in a package rule that matches each file under `k8s/bases/`, and SHALL give the Docker minor, patch and digest updates of that folder the group `k8s base images`.

#### Scenario: The preset passes the Renovate config validator

- **WHEN** `bash -c 'npx --yes --package renovate renovate-config-validator --strict renovate/k8s.json'` runs
- **THEN** it exits with status 0 and prints `Config validated successfully`

### Requirement: The Releases table names the dependency commit that releases

The `Releases` table of `README.md` SHALL have a row that states a `fix(deps)` update of an image under `k8s/bases/` gives the next patch version.

#### Scenario: The README passes the private-data guard

- **WHEN** `uv run scripts/private-data-scan.sh dir .` runs after the row is added
- **THEN** it exits with status 0 and reports no finding

### Requirement: The next base image update releases

The next Renovate update of an image under `k8s/bases/` after the merge SHALL open a pull request whose title starts with `fix(deps):`, and the release that follows SHALL hold the new image pin.

#### Scenario: The next update pull request releases

- **WHEN** Renovate opens the next update pull request of an image under `k8s/bases/` after the merge to `main`, and `gh pr view <number> --json title` prints its title
- **THEN** the live check `Semantic PR title` passes with a title that starts with `fix(deps):`, and the release tag that follows holds the new image pin
